<?php

/**
 * Runs inside the disposable local WordPress stack:
 *   docker compose ... run --rm wpcli eval-file <this file>
 * Creates throwaway users and removes them and their scores afterwards.
 */

function arcade_expect($condition, $message)
{
    if (!$condition) {
        throw new RuntimeException($message);
    }
}

function arcade_request($method, $path, $params, $token)
{
    wp_set_current_user(0);
    $request = new WP_REST_Request($method, '/crux/v1/arcade/' . $path);
    if ($method === 'GET') {
        $request->set_query_params($params);
    } else {
        $request->set_header('Content-Type', 'application/json');
        $request->set_body(wp_json_encode($params));
    }
    if ($token) {
        $request->set_header('Authorization', 'Bearer ' . $token);
    }
    return rest_do_request($request);
}

$tokens = array();
$ids = array();
require_once CRUX_CLIMBING_GYM_PLUGIN_DIR . 'includes/class-crux-auth.php';
$auth = new ReflectionMethod('Crux_Auth', 'generate_token');
$auth->setAccessible(true);
foreach (array('anna', 'ben', 'cleo') as $name) {
    $login = 'arcade_' . $name . '_' . wp_rand();
    $id = wp_create_user($login, wp_generate_password(), $login . '@example.com');
    arcade_expect(!is_wp_error($id), 'Could not create a test user.');
    $ids[$name] = $id;
    $tokens[$name] = $auth->invoke(new Crux_Auth(), $id);
}

try {
    $save = function ($name, $gifts, $time, $environment = 'test') use ($tokens) {
        return arcade_request('POST', 'scores', array('gifts' => $gifts, 'time_ms' => $time, 'environment' => $environment), $tokens[$name]);
    };
    arcade_expect(in_array(arcade_request('GET', 'leaderboard', array(), null)->get_status(), array(401, 403), true), 'Signed-out visitors must be refused.');
    $_COOKIE['wordpress_logged_in_forged'] = get_userdata($ids['anna'])->user_login . '|' . (time() + 999) . '|x|y';
    arcade_expect(in_array(arcade_request('GET', 'leaderboard', array(), null)->get_status(), array(401, 403), true), 'Forged cookies must be refused.');
    unset($_COOKIE['wordpress_logged_in_forged']);

    $base = arcade_request('GET', 'leaderboard', array('environment' => 'test'), $tokens['anna'])->get_data();
    arcade_expect($base['me'] === null, 'New climbers have no rank.');

    arcade_expect($save('anna', 12, 60000)->get_status() === 200, 'A valid score must be saved.');
    $save('ben', 12, 50000);
    $save('cleo', 20, 90000);
    $mine = $save('anna', 9, 20000)->get_data()['me'];
    arcade_expect($mine['gifts'] === 12 && $mine['time_ms'] === 60000, 'A worse run must not replace the best, even if faster.');
    $mine = $save('anna', 12, 55000)->get_data()['me'];
    arcade_expect($mine['time_ms'] === 55000, 'A faster run with equal gifts must win.');
    $mine = $save('anna', 15, 99000)->get_data()['me'];
    arcade_expect($mine['gifts'] === 15 && $mine['time_ms'] === 99000, 'More gifts must win and keep their own time.');

    $board = arcade_request('GET', 'leaderboard', array('environment' => 'test'), $tokens['ben'])->get_data();
    arcade_expect($board['total'] === $base['total'] + 3, 'Every climber counts once.');
    $own = array_values(array_filter($board['entries'], function ($e) { return $e['is_me']; }));
    arcade_expect(count($own) === 1 && $own[0]['rank'] === $board['me']['rank'], 'The current climber must be marked with a matching rank.');
    $order = array_column($board['entries'], 'gifts');
    $sorted = $order;
    rsort($sorted);
    arcade_expect($order === $sorted, 'The board must be ordered by gifts.');
    arcade_expect(!array_key_exists('user_id', $board['entries'][0]), 'User ids must stay private.');
    $production = arcade_request('GET', 'leaderboard', array('environment' => 'production'), $tokens['anna'])->get_data();
    arcade_expect($production['me'] === null, 'Test scores must not reach production.');

    foreach (array(array(31, 60000), array(0, 60000), array(10, 100), array('x', 60000)) as $bad) {
        arcade_expect($save('anna', $bad[0], $bad[1])->get_status() === 400, 'Impossible scores must be rejected.');
    }
    arcade_expect($save('anna', 10, 60000, 'other')->get_status() === 400, 'Unknown environments must be rejected.');
    echo "Arcade leaderboard checks passed.\n";
} finally {
    global $wpdb;
    require_once ABSPATH . 'wp-admin/includes/user.php';
    foreach ($ids as $id) {
        $wpdb->delete($wpdb->prefix . 'crux_arcade_scores', array('user_id' => $id));
        wp_delete_user($id);
    }
}
