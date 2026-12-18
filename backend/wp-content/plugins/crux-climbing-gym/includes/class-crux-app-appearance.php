<?php

if (!defined('WPINC')) {
    die;
}

class Crux_App_Appearance
{
    const OPTION = 'crux_app_appearance';

    public static function register()
    {
        add_action('admin_menu', array(__CLASS__, 'register_menu'), 20);
        add_action('admin_post_crux_save_app_appearance', array(__CLASS__, 'save'));
        add_action('rest_api_init', array(__CLASS__, 'register_routes'));
    }

    public static function themes()
    {
        return array(
            'none' => 'Off (standard appearance)',
            'halloween' => 'Halloween',
            'winter' => 'Winter',
        );
    }

    public static function settings()
    {
        $settings = get_option(self::OPTION, false);
        if ($settings === false) {
            // First installation previews Halloween only on the test app.
            $settings = array('production' => 'none', 'test' => 'halloween');
            add_option(self::OPTION, $settings);
        }

        $result = array('production' => 'none', 'test' => 'none');
        if (!is_array($settings)) {
            error_log('Crux app appearance: invalid saved settings.');
            return $result;
        }

        foreach ($result as $environment => $theme) {
            $value = $settings[$environment] ?? 'none';
            if (!is_string($value) || !array_key_exists($value, self::themes())) {
                error_log('Crux app appearance: unsupported saved theme for ' . $environment);
                continue;
            }
            $result[$environment] = $value;
        }
        return $result;
    }

    public static function sanitize_settings($input)
    {
        if (!is_array($input)) {
            return new WP_Error('invalid_app_appearance', 'Invalid appearance settings.');
        }
        $settings = array();
        foreach (array('production', 'test') as $environment) {
            $theme = $input[$environment] ?? null;
            if (!is_string($theme) || !array_key_exists($theme, self::themes())) {
                return new WP_Error('invalid_app_theme', 'Choose a supported theme for each environment.');
            }
            $settings[$environment] = $theme;
        }
        return $settings;
    }

    public static function register_routes()
    {
        register_rest_route('crux/v1', '/app-appearance', array(
            'methods' => 'GET',
            'permission_callback' => '__return_true',
            'callback' => array(__CLASS__, 'get_appearance'),
            'args' => array(
                'environment' => array(
                    'type' => 'string',
                    'enum' => array('production', 'test'),
                    'default' => 'production',
                ),
            ),
        ));
    }

    public static function get_appearance($request)
    {
        $environment = $request['environment'];
        if (!in_array($environment, array('production', 'test'), true)) {
            return new WP_Error('invalid_environment', 'Unknown app environment.', array('status' => 400));
        }
        $settings = self::settings();
        return new WP_REST_Response(
            array('theme' => $settings[$environment]),
            200,
            array('Cache-Control' => 'no-store, max-age=0')
        );
    }

    public static function register_menu()
    {
        add_submenu_page(
            'crux-climbing-gym',
            'App appearance',
            'App appearance',
            'manage_options',
            'crux-app-appearance',
            array(__CLASS__, 'display')
        );
    }

    public static function save()
    {
        if (!current_user_can('manage_options')) {
            wp_die('You cannot change app appearance.', '', array('response' => 403));
        }
        check_admin_referer('crux_app_appearance');
        $settings = self::sanitize_settings(wp_unslash($_POST['themes'] ?? array()));
        if (is_wp_error($settings)) {
            wp_die(esc_html($settings->get_error_message()), '', array('response' => 400));
        }
        update_option(self::OPTION, $settings);
        wp_safe_redirect(admin_url('admin.php?page=crux-app-appearance&updated=1'));
        exit;
    }

    public static function display()
    {
        if (!current_user_can('manage_options')) {
            wp_die('You cannot change app appearance.', '', array('response' => 403));
        }
        $settings = self::settings();
        ?>
        <div class="wrap">
            <h1>App appearance</h1>
            <?php if (isset($_GET['updated']) && $_GET['updated'] === '1') : ?>
                <div class="notice notice-success"><p>App appearance saved.</p></div>
            <?php endif; ?>
            <p>Choose a seasonal theme, or turn it off to restore the standard appearance. Members keep their own light/dark preference.</p>
            <form method="post" action="<?php echo esc_url(admin_url('admin-post.php')); ?>">
                <input type="hidden" name="action" value="crux_save_app_appearance" />
                <?php wp_nonce_field('crux_app_appearance'); ?>
                <table class="form-table" role="presentation">
                    <?php foreach (array('test' => 'Test app (/climb_test/)', 'production' => 'Production app (/climb/)') as $environment => $label) : ?>
                        <tr>
                            <th scope="row"><label for="theme-<?php echo esc_attr($environment); ?>"><?php echo esc_html($label); ?></label></th>
                            <td>
                                <select id="theme-<?php echo esc_attr($environment); ?>" name="themes[<?php echo esc_attr($environment); ?>]">
                                    <?php foreach (self::themes() as $id => $name) : ?>
                                        <option value="<?php echo esc_attr($id); ?>" <?php selected($settings[$environment], $id); ?>><?php echo esc_html($name); ?></option>
                                    <?php endforeach; ?>
                                </select>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                </table>
                <p class="description">Test and production are independent. Open apps pick up changes within two minutes, or when reopened. No frontend deployment is needed to switch an installed theme on or off.</p>
                <?php submit_button('Save appearance'); ?>
            </form>
        </div>
        <?php
    }
}
