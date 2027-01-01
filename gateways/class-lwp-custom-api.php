<?php
/**
 * LWP_CUSTOM_Api class.
 *
 * Sends OTP SMS through the custom HTTP API configured in plugin settings.
 *
 * @package Karavi Login SMS
 */

if (!defined('ABSPATH')) {
    exit;
}

/**
 * Class LWP_CUSTOM_Api.
 */
class LWP_CUSTOM_Api
{
    /** @var string */
    public $url;
    /** @var string */
    public $header;
    /** @var string */
    public $body;
    /** @var string */
    public $method;
    /** @var string */
    public $smsText;

    public function __construct()
    {
        $options = get_option('idehweb_lwp_settings');
        if (!is_array($options)) {
            $options = array();
        }
        $this->header = isset($options['idehweb_custom_api_header']) ? $options['idehweb_custom_api_header'] : '';
        $this->body = isset($options['idehweb_custom_api_body']) ? $options['idehweb_custom_api_body'] : '';
        $this->url = isset($options['idehweb_custom_api_url']) ? $options['idehweb_custom_api_url'] : '';
        $this->method = isset($options['idehweb_custom_api_method']) && $options['idehweb_custom_api_method'] !== '' ? $options['idehweb_custom_api_method'] : 'GET';
        $this->smsText = isset($options['idehweb_custom_api_smstext']) ? $options['idehweb_custom_api_smstext'] : '';
    }

    public function lwp_replace_strings($string, $phone, $code, $message = '')
    {
        $string = (string) $string;
        $string = str_replace('${phone_number}', (string) $phone, $string);
        $string = str_replace('${code}', (string) $code, $string);
        $string = str_replace('${message}', (string) $message, $string);
        return $string;
    }

    public function lwp_send_sms($phone, $code)
    {
        $phone = (string) $phone;
        $code = (string) $code;
        $res_param = array(
            'code' => $code,
            'phone' => $phone,
        );
        $url = trim((string) $this->url);
        if ($url === '') {
            return array(
                'success' => false,
                'userMessage' => __('Custom SMS gateway URL is not configured.', 'karavi-login-sms'),
                'devMessage' => 'Custom API URL is empty.',
                'resParam' => $res_param,
            );
        }

        $message = $this->lwp_replace_strings($this->smsText, $phone, $code);
        $url = $this->lwp_replace_strings($url, $phone, $code, $message);
        $header_raw = trim($this->lwp_replace_strings($this->header, $phone, $code, $message));
        $headers = array();
        if ($header_raw !== '') {
            $decoded_headers = json_decode($header_raw, true);
            if (!is_array($decoded_headers)) {
                return array(
                    'success' => false,
                    'userMessage' => __('Custom SMS gateway header is not valid JSON.', 'karavi-login-sms'),
                    'devMessage' => 'Custom API header must be a valid JSON object: ' . json_last_error_msg(),
                    'resParam' => $res_param,
                );
            }
            $headers = $decoded_headers;
        }
        $body_raw = $this->lwp_replace_strings($this->body, $phone, $code, $message);
        $method = strtoupper(trim((string) $this->method));

        if ($method === 'GET') {
            if ($body_raw !== '') {
                $body_params = json_decode($body_raw, true);
                if (is_array($body_params)) {
                    $url = add_query_arg($body_params, $url);
                }
            }
            $response = wp_safe_remote_get($url, array('timeout' => 30, 'headers' => $headers));
        } else {
            $args = array('timeout' => 30, 'headers' => $headers);
            if ($body_raw !== '') {
                $args['body'] = $body_raw;
            }
            $response = wp_safe_remote_post($url, $args);
        }

        if (is_wp_error($response)) {
            return array(
                'success' => false,
                'userMessage' => __('SMS could not be sent.', 'karavi-login-sms'),
                'devMessage' => $response->get_error_message(),
                'resParam' => $res_param,
            );
        }

        $status_code = (int) wp_remote_retrieve_response_code($response);
        $body = wp_remote_retrieve_body($response);
        $decoded = json_decode($body, true);
        $success = ($status_code >= 200 && $status_code < 300);
        if ($success && is_array($decoded)) {
            if (isset($decoded['success']) && !$decoded['success']) {
                $success = false;
            }
            if (isset($decoded['status'])) {
                $status = strtolower((string) $decoded['status']);
                if (in_array($status, array('error', 'failed', 'fail', 'false', '0'), true)) {
                    $success = false;
                }
            }
            if (isset($decoded['error']) && $decoded['error'] !== '' && $decoded['error'] !== null && $decoded['error'] !== false) {
                $success = false;
            }
        }

        return array(
            'success' => $success,
            'userMessage' => $success ? __('SMS sent successfully.', 'karavi-login-sms') : __('SMS could not be sent.', 'karavi-login-sms'),
            'devMessage' => $body,
            'resParam' => $res_param,
        );
    }
}
