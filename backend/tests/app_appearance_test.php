<?php

define('WPINC', 'wp-includes');

$options = array();
$routes = array();
$can_manage = false;
$valid_nonce = false;
$actions = array();
$parent_menu_registered = false;

class WP_Error
{
    public $code;
    private $message;

    public function __construct($code, $message, $data = null)
    {
        $this->code = $code;
        $this->message = $message;
    }

    public function get_error_message()
    {
        return $this->message;
    }
}

class WP_REST_Response
{
    public $data;
    public $headers;

    public function __construct($data, $status, $headers)
    {
        $this->data = $data;
        $this->headers = $headers;
    }
}

function get_option($key, $default = false)
{
    return $GLOBALS['options'][$key] ?? $default;
}

function add_option($key, $value)
{
    if (array_key_exists($key, $GLOBALS['options'])) {
        return false;
    }
    $GLOBALS['options'][$key] = $value;
    return true;
}

function update_option($key, $value)
{
    $GLOBALS['options'][$key] = $value;
}

function register_rest_route($namespace, $path, $args)
{
    $GLOBALS['routes'][$path] = $args;
}

function add_action($name, $callback, $priority = 10)
{
    $GLOBALS['actions'][$name][$priority][] = $callback;
}

function add_submenu_page($parent, $title, $label, $capability, $slug, $callback)
{
    expect($GLOBALS['parent_menu_registered'], 'The appearance submenu must register after the gym menu.');
    expect($capability === 'manage_options', 'Appearance controls must require administrator capabilities.');
}

function current_user_can($capability)
{
    return $capability === 'manage_options' && $GLOBALS['can_manage'];
}

function check_admin_referer($action)
{
    if ($action !== 'crux_app_appearance' || !$GLOBALS['valid_nonce']) {
        throw new RuntimeException('Invalid nonce', 403);
    }
}

function wp_die($message, $title, $args)
{
    throw new RuntimeException($message, $args['response']);
}

function wp_unslash($input)
{
    return $input;
}

function is_wp_error($value)
{
    return $value instanceof WP_Error;
}

function esc_html($value)
{
    return htmlspecialchars($value, ENT_QUOTES);
}

function expect($condition, $message)
{
    if (!$condition) {
        throw new RuntimeException($message);
    }
}

require __DIR__ . '/../wp-content/plugins/crux-climbing-gym/includes/class-crux-app-appearance.php';

Crux_App_Appearance::register();
add_action('admin_menu', function () {
    $GLOBALS['parent_menu_registered'] = true;
});
ksort($actions['admin_menu']);
foreach ($actions['admin_menu'] as $callbacks) {
    foreach ($callbacks as $callback) {
        call_user_func($callback);
    }
}

$settings = Crux_App_Appearance::settings();
expect($settings === array('production' => 'none', 'test' => 'halloween'), 'Initial preview must not enable production.');
expect(Crux_App_Appearance::get_appearance(array('environment' => 'test'))->data['theme'] === 'halloween', 'Test API should expose Halloween.');
expect(Crux_App_Appearance::get_appearance(array('environment' => 'production'))->data === array('theme' => 'none'), 'Public API must only expose the selected theme.');

$off = Crux_App_Appearance::sanitize_settings(array('test' => 'none', 'production' => 'none'));
expect(!is_wp_error($off), 'Turning themes off must be supported.');
update_option(Crux_App_Appearance::OPTION, $off);
expect(Crux_App_Appearance::settings() === $off, 'Initialization must not turn a saved theme back on.');
expect(Crux_App_Appearance::get_appearance(array('environment' => 'test'))->data['theme'] === 'none', 'The API must immediately reflect disabling a theme.');
expect(strpos(Crux_App_Appearance::get_appearance(array('environment' => 'test'))->headers['Cache-Control'], 'no-store') !== false, 'Appearance responses must not be cached.');

$swapped = Crux_App_Appearance::sanitize_settings(array('test' => 'none', 'production' => 'halloween'));
update_option(Crux_App_Appearance::OPTION, $swapped);
expect(Crux_App_Appearance::get_appearance(array('environment' => 'test'))->data['theme'] === 'none', 'Test must not inherit production settings.');
expect(Crux_App_Appearance::get_appearance(array('environment' => 'production'))->data['theme'] === 'halloween', 'Production must have its own setting.');

$winter = Crux_App_Appearance::sanitize_settings(array('test' => 'winter', 'production' => 'none'));
expect(!is_wp_error($winter) && $winter['test'] === 'winter', 'The winter theme must be selectable.');

foreach (array(null, array(), array('test' => 'unknown', 'production' => 'none'), array('test' => array('halloween'), 'production' => 'none')) as $invalid) {
    expect(is_wp_error(Crux_App_Appearance::sanitize_settings($invalid)), 'Invalid theme settings must be rejected.');
}
expect(is_wp_error(Crux_App_Appearance::get_appearance(array('environment' => '../test'))), 'Invalid environments must be rejected.');

Crux_App_Appearance::register_routes();
expect($routes['/app-appearance']['methods'] === 'GET', 'Public clients must not be able to update settings.');
expect($routes['/app-appearance']['args']['environment']['default'] === 'production', 'Unspecified environment must default to production.');

foreach (array(array(false, true, 403), array(true, false, 403), array(true, true, 400)) as $case) {
    list($can_manage, $valid_nonce, $expected_status) = $case;
    $_POST['themes'] = array('test' => 'untrusted', 'production' => 'none');
    try {
        Crux_App_Appearance::save();
        throw new LogicException('Unauthorized or invalid save was accepted.');
    } catch (RuntimeException $error) {
        expect($error->getCode() === $expected_status, 'Settings must enforce capabilities, nonce and validation.');
    }
    expect(Crux_App_Appearance::settings() === $swapped, 'Rejected requests must not change saved settings.');
}

echo "App appearance backend checks passed.\n";
