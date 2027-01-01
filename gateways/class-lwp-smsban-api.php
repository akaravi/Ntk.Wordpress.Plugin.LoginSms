<?php
/**
 * LWP_Smsban_Api class.
 *
 * Sends OTP SMS through the SMSBan HTTP API configured in plugin settings.
 *
 * @package Karavi Login SMS
 */

if (!defined('ABSPATH')) {
    exit;
}

/**
 * Class LWP_Smsban_Api.
 */
class LWP_Smsban_Api
{
    /** @var string */
    public $baseUrl;
    /** @var string */
    public $username;
    /** @var string */
    public $password;
    /** @var string */
    public $from;
    /** @var string */
    public $smsText;

    public function __construct()
    {
        $options = get_option('idehweb_lwp_settings');
        if (!is_array($options)) {
            $options = array();
        }
        $this->baseUrl = !empty($options['idehweb_smsban_api_url']) ? $options['idehweb_smsban_api_url'] : 'https://smsban.com/api/';
        $this->username = isset($options['idehweb_smsban_username']) ? $options['idehweb_smsban_username'] : '';
        $this->password = isset($options['idehweb_smsban_password']) ? $options['idehweb_smsban_password'] : '';
        $this->from = isset($options['idehweb_smsban_from']) ? $options['idehweb_smsban_from'] : '';
        $this->smsText = !empty($options['idehweb_smsban_smstext']) ? $options['idehweb_smsban_smstext'] : __('Verification code: ${code}', 'karavi-login-sms');
    }

    public function lwp_replace_strings($string, $phone, $code)
    {
        $string = (string) $string;
        $string = str_replace('${phone_number}', (string) $phone, $string);
        $string = str_replace('${code}', (string) $code, $string);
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

        $prepared = $this->lwp_prepare_destination($phone);
        if (isset($prepared['success']) && !$prepared['success']) {
            return array(
                'success' => false,
                'userMessage' => $prepared['userMessage'],
                'devMessage' => $prepared['devMessage'],
                'resParam' => $res_param,
            );
        }

        $to = $prepared['to'];
        $res_param['phone'] = $to;

        $text = $this->lwp_replace_strings($this->smsText, $to, $code);
        if ($text === '') {
            $text = $code;
        }

        $result = $this->lwp_request_sms($to, $text);

        return array(
            'success' => $result['success'],
            'userMessage' => $result['success'] ? __('SMS sent successfully.', 'karavi-login-sms') : __('SMS could not be sent.', 'karavi-login-sms'),
            'devMessage' => $result['error'] !== '' ? $result['error'] : $result['body'],
            'resParam' => $res_param,
        );
    }

    /**
     * Send a free-form test SMS and expose the provider response or error.
     *
     * @param string $phone Recipient phone number, entered by the administrator.
     * @param string $text  SMS text sent verbatim (placeholders are not replaced).
     * @return array
     */
    public function lwp_send_test_sms($phone, $text)
    {
        $phone = (string) $phone;
        $text = (string) $text;

        $prepared = $this->lwp_prepare_destination($phone);
        if (isset($prepared['success']) && !$prepared['success']) {
            return array(
                'success' => false,
                'userMessage' => $prepared['userMessage'],
                'devMessage' => $prepared['devMessage'],
                'to' => '',
                'httpCode' => 0,
                'providerResponse' => '',
                'requestError' => '',
            );
        }

        $to = $prepared['to'];
        $result = $this->lwp_request_sms($to, $text);

        return array(
            'success' => $result['success'],
            'userMessage' => $result['success'] ? __('SMS sent successfully.', 'karavi-login-sms') : __('SMS could not be sent.', 'karavi-login-sms'),
            'devMessage' => $result['error'] !== '' ? $result['error'] : $result['body'],
            'to' => $to,
            'httpCode' => $result['httpCode'],
            'providerResponse' => $result['body'],
            'requestError' => $result['error'],
        );
    }

    /**
     * Validate the configured SMSBan account and normalize the recipient number.
     *
     * @param string $phone Raw recipient phone number.
     * @return array Either array('to' => string) or an error array with success=false.
     */
    private function lwp_prepare_destination($phone)
    {
        if ($this->baseUrl === '' || $this->username === '' || $this->password === '' || $this->from === '') {
            return array(
                'success' => false,
                'userMessage' => __('SMSBan settings are incomplete.', 'karavi-login-sms'),
                'devMessage' => 'SMSBan settings are incomplete: API URL, username, password and sender number are required.',
            );
        }

        $to = $this->lwp_format_phone($phone);
        if ($to === '+') {
            return array(
                'success' => false,
                'userMessage' => __('Phone number is invalid.', 'karavi-login-sms'),
                'devMessage' => 'Invalid phone number for SMSBan.',
            );
        }

        return array('to' => $to);
    }

    /**
     * Perform the SMSBan SMS_SEND HTTP request.
     *
     * @param string $to   Normalized recipient number.
     * @param string $text SMS text.
     * @return array success, httpCode, body, error.
     */
    private function lwp_request_sms($to, $text)
    {
        $url = add_query_arg(array(
            'action' => 'SMS_SEND',
            'username' => $this->username,
            'password' => $this->password,
            'api' => '1',
            'from' => $this->from,
            'API_CHANGE_ALLOW' => 'true',
            'to' => $to,
            'FLASH' => '0',
            'text' => $text,
        ), $this->baseUrl);

        $response = wp_safe_remote_get($url, array('timeout' => 30, 'redirection' => 0));
        if (is_wp_error($response)) {
            return array(
                'success' => false,
                'httpCode' => 0,
                'body' => '',
                'error' => $response->get_error_message(),
            );
        }

        $status_code = (int) wp_remote_retrieve_response_code($response);
        $body = (string) wp_remote_retrieve_body($response);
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
            'httpCode' => $status_code,
            'body' => $body,
            'error' => '',
        );
    }

    private function lwp_format_phone($phone)
    {
        $phone = preg_replace('/[^0-9+]/', '', (string) $phone);
        if (strpos($phone, '+') === 0) {
            return '+' . ltrim(str_replace('+', '', $phone), '0');
        }
        if (strpos($phone, '00') === 0) {
            return '+' . substr($phone, 2);
        }
        return '+' . ltrim($phone, '0');
    }
}
