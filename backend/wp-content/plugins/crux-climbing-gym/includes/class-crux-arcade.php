<?php

if (!defined('WPINC')) {
    die;
}

/**
 * Leaderboard of the hidden winter climbing game.
 *
 * Keeps one best run per climber. Test and production boards are separate even
 * though both apps share this WordPress installation. Runs are reported by the
 * app, so the limits below only reject impossible results.
 */
class Crux_Arcade
{
    const DB_VERSION = '1';
    const DB_VERSION_OPTION = 'crux_arcade_db_version';
    const ENVIRONMENTS = array('production', 'test');
    const BOARD_SIZE = 20;

    // 10 gifts to start with, plus 4 on each of the 5 hard paths.
    const MAX_GIFTS = 30;
    // 30 holds, each needing about a quarter of a second of lunging.
    const MIN_TIME_MS = 7000;
    const MAX_TIME_MS = 3600000;

    public static function register()
    {
        add_action('rest_api_init', array(__CLASS__, 'register_routes'));
    }

    public static function register_routes()
    {
        $environment = array(
            'type' => 'string',
            'enum' => self::ENVIRONMENTS,
            'default' => 'production',
        );
        register_rest_route('crux/v1', '/arcade/leaderboard', array(
            'methods' => 'GET',
            'callback' => array(__CLASS__, 'get_leaderboard'),
            'permission_callback' => array(__CLASS__, 'is_signed_in'),
            'args' => array('environment' => $environment),
        ));
        register_rest_route('crux/v1', '/arcade/scores', array(
            'methods' => 'POST',
            'callback' => array(__CLASS__, 'save_score'),
            'permission_callback' => array(__CLASS__, 'is_signed_in'),
            'args' => array(
                'environment' => $environment,
                'gifts' => array(
                    'type' => 'integer',
                    'required' => true,
                    'minimum' => 1,
                    'maximum' => self::MAX_GIFTS,
                ),
                'time_ms' => array(
                    'type' => 'integer',
                    'required' => true,
                    'minimum' => self::MIN_TIME_MS,
                    'maximum' => self::MAX_TIME_MS,
                ),
            ),
        ));
    }

    public static function is_signed_in($request)
    {
        $api = new Crux_API();
        // Signs the user in from the app token; requires a verified user.
        return $api->check_user_permissions($request) && get_current_user_id() > 0;
    }

    public static function get_leaderboard($request)
    {
        self::ensure_table();
        return self::board($request['environment']);
    }

    public static function save_score($request)
    {
        global $wpdb;

        self::ensure_table();
        $table = self::table();
        // MySQL applies these assignments in order, so gifts must come last.
        $saved = $wpdb->query($wpdb->prepare(
            "INSERT INTO $table (environment, user_id, gifts, time_ms, achieved_at)
             VALUES (%s, %d, %d, %d, %s)
             ON DUPLICATE KEY UPDATE
                achieved_at = IF(VALUES(gifts) > gifts OR (VALUES(gifts) = gifts AND VALUES(time_ms) < time_ms), VALUES(achieved_at), achieved_at),
                time_ms = IF(VALUES(gifts) > gifts OR (VALUES(gifts) = gifts AND VALUES(time_ms) < time_ms), VALUES(time_ms), time_ms),
                gifts = GREATEST(gifts, VALUES(gifts))",
            $request['environment'],
            get_current_user_id(),
            (int) $request['gifts'],
            (int) $request['time_ms'],
            current_time('mysql', true)
        ));
        if ($saved === false) {
            error_log('Crux arcade: could not save a score: ' . $wpdb->last_error);
            return new WP_Error('arcade_save_failed', 'Your score could not be saved.', array('status' => 500));
        }
        return self::board($request['environment']);
    }

    /**
     * Ranked by most gifts, then fastest climb. Equal runs share a rank.
     */
    private static function board($environment)
    {
        global $wpdb;

        $table = self::table();
        $nicknames = $wpdb->prefix . 'crux_user_nicknames';
        $user_id = get_current_user_id();

        $rows = $wpdb->get_results($wpdb->prepare(
            "SELECT s.user_id, s.gifts, s.time_ms,
                    COALESCE(NULLIF(n.nickname, ''), u.display_name) AS name
             FROM $table s
             INNER JOIN {$wpdb->users} u ON u.ID = s.user_id
             LEFT JOIN $nicknames n ON n.user_id = s.user_id
             WHERE s.environment = %s
             ORDER BY s.gifts DESC, s.time_ms ASC, s.achieved_at ASC, s.user_id ASC
             LIMIT %d",
            $environment,
            self::BOARD_SIZE
        ));
        if ($wpdb->last_error) {
            error_log('Crux arcade: could not load the leaderboard: ' . $wpdb->last_error);
            return new WP_Error('arcade_load_failed', 'The leaderboard is unavailable.', array('status' => 500));
        }

        $entries = array();
        $previous = null;
        foreach ($rows as $index => $row) {
            $tied = $previous && $previous->gifts === $row->gifts && $previous->time_ms === $row->time_ms;
            $entries[] = array(
                'rank' => $tied ? $entries[$index - 1]['rank'] : $index + 1,
                'name' => $row->name,
                'gifts' => (int) $row->gifts,
                'time_ms' => (int) $row->time_ms,
                'is_me' => (int) $row->user_id === $user_id,
            );
            $previous = $row;
        }

        $total = (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM $table s INNER JOIN {$wpdb->users} u ON u.ID = s.user_id WHERE s.environment = %s",
            $environment
        ));
        $mine = $wpdb->get_row($wpdb->prepare(
            "SELECT gifts, time_ms FROM $table WHERE environment = %s AND user_id = %d",
            $environment,
            $user_id
        ));
        $me = null;
        if ($mine) {
            $ahead = (int) $wpdb->get_var($wpdb->prepare(
                "SELECT COUNT(*) FROM $table s INNER JOIN {$wpdb->users} u ON u.ID = s.user_id
                 WHERE s.environment = %s AND (s.gifts > %d OR (s.gifts = %d AND s.time_ms < %d))",
                $environment,
                $mine->gifts,
                $mine->gifts,
                $mine->time_ms
            ));
            $me = array(
                'rank' => $ahead + 1,
                'gifts' => (int) $mine->gifts,
                'time_ms' => (int) $mine->time_ms,
            );
        }

        return new WP_REST_Response(
            array('entries' => $entries, 'me' => $me, 'total' => $total),
            200,
            array('Cache-Control' => 'no-store, max-age=0')
        );
    }

    private static function table()
    {
        global $wpdb;
        return $wpdb->prefix . 'crux_arcade_scores';
    }

    /**
     * Created on first use, so installing this never touches the gym's tables.
     */
    private static function ensure_table()
    {
        global $wpdb;

        if (get_option(self::DB_VERSION_OPTION) === self::DB_VERSION) {
            return;
        }
        require_once ABSPATH . 'wp-admin/includes/upgrade.php';
        $table = self::table();
        dbDelta("CREATE TABLE $table (
            environment varchar(16) NOT NULL,
            user_id bigint(20) unsigned NOT NULL,
            gifts smallint(5) unsigned NOT NULL,
            time_ms int(10) unsigned NOT NULL,
            achieved_at datetime NOT NULL,
            PRIMARY KEY  (environment,user_id),
            KEY ranking (environment,gifts,time_ms)
        ) {$wpdb->get_charset_collate()};");
        if ($wpdb->get_var($wpdb->prepare('SHOW TABLES LIKE %s', $table)) !== $table) {
            error_log('Crux arcade: could not create the scores table: ' . $wpdb->last_error);
            return;
        }
        update_option(self::DB_VERSION_OPTION, self::DB_VERSION);
    }
}
