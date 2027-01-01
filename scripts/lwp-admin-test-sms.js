(function ($) {
  'use strict';

  var settings = window.lwpSmsbanTest || {};
  var i18n = settings.i18n || {};

  function el(tag, className, text) {
    var node = document.createElement(tag);
    if (className) {
      node.className = className;
    }
    if (text !== undefined && text !== null) {
      node.textContent = String(text);
    }
    return node;
  }

  $(function () {
    var $overlay = $('#lwp-smsban-test-modal');
    if (!$overlay.length) {
      return;
    }

    var $dialog = $overlay.find('.lwp-smsban-test-dialog');
    var $phone = $('#lwp-smsban-test-phone');
    var $text = $('#lwp-smsban-test-text');
    var $send = $overlay.find('.lwp-smsban-test-send');
    var $result = $overlay.find('.lwp-smsban-test-result');
    var lastFocused = null;
    var sending = false;

    function isOpen() {
      return !$overlay.is('[hidden]');
    }

    function focusableControls() {
      return $dialog
        .find('button:not(:disabled), input, textarea, select, a[href]')
        .filter(':visible');
    }

    function openModal() {
      lastFocused = document.activeElement;
      $result.empty().attr('hidden', 'hidden').removeClass('is-success is-error');
      $overlay.removeAttr('hidden');
      $phone.trigger('focus');
    }

    function closeModal() {
      if (!isOpen()) {
        return;
      }
      $overlay.attr('hidden', 'hidden');
      if (lastFocused && typeof lastFocused.focus === 'function') {
        lastFocused.focus();
      }
    }

    function renderResult(data) {
      var success = !!(data && data.success);
      var statusText = success
        ? i18n.success
        : (data && data.message ? data.message : i18n.failed);

      $result
        .empty()
        .removeClass('is-success is-error')
        .addClass(success ? 'is-success' : 'is-error');

      $result.append(el('p', 'lwp-smsban-test-status', statusText));

      var meta = [];
      if (success && data && data.to) {
        meta.push(i18n.to + ' ' + data.to);
      }
      if (data && data.httpCode) {
        meta.push(i18n.httpStatus + ' ' + data.httpCode);
      }
      if (meta.length) {
        $result.append(el('p', 'lwp-smsban-test-meta', meta.join(' - ')));
      }

      var providerResponse = data && data.providerResponse ? String(data.providerResponse) : '';
      if (providerResponse) {
        $result.append(el('p', 'lwp-smsban-test-label', i18n.providerResponse));
        $result.append(el('pre', 'lwp-smsban-test-response', providerResponse));
      } else if (!success && data && data.devMessage) {
        $result.append(el('p', 'lwp-smsban-test-label', i18n.errorLabel));
        $result.append(el('pre', 'lwp-smsban-test-response', String(data.devMessage)));
      }

      $result.removeAttr('hidden');
    }

    function renderLoading() {
      $result
        .empty()
        .removeClass('is-success is-error')
        .append(el('p', 'lwp-smsban-test-status', i18n.sending))
        .removeAttr('hidden');
    }

    function send() {
      if (sending) {
        return;
      }

      var phone = String($phone.val() || '').trim();
      var text = String($text.val() || '').trim();

      if (!phone) {
        renderResult({ success: false, message: i18n.emptyPhone });
        $phone.trigger('focus');
        return;
      }
      if (!text) {
        renderResult({ success: false, message: i18n.emptyText });
        $text.trigger('focus');
        return;
      }

      sending = true;
      $send.prop('disabled', true).text(i18n.sending);
      renderLoading();

      $.ajax({
        url: settings.ajaxUrl,
        type: 'POST',
        dataType: 'json',
        data: {
          action: 'idehweb_lwp_smsban_test_sms',
          security: settings.nonce,
          phone: phone,
          text: text
        }
      }).done(function (response) {
        renderResult(response);
      }).fail(function (xhr) {
        var data = xhr && xhr.responseJSON ? xhr.responseJSON : null;
        if (data && typeof data === 'object' && ('success' in data || 'message' in data)) {
          renderResult(data);
        } else {
          renderResult({ success: false, message: i18n.networkError });
        }
      }).always(function () {
        sending = false;
        $send.prop('disabled', false).text(i18n.send);
      });
    }

    $(document).on('click', '.lwp-smsban-test-open', function (e) {
      e.preventDefault();
      openModal();
    });

    $overlay.on('click', function (e) {
      if (e.target === $overlay.get(0)) {
        closeModal();
      }
    });

    $overlay.on('click', '.lwp-smsban-test-close, .lwp-smsban-test-cancel', function (e) {
      e.preventDefault();
      closeModal();
    });

    $send.on('click', send);

    $phone.on('keydown', function (e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        send();
      }
    });

    $(document).on('keydown', function (e) {
      if (!isOpen()) {
        return;
      }

      if (e.key === 'Escape') {
        e.preventDefault();
        closeModal();
        return;
      }

      if (e.key === 'Tab') {
        var controls = focusableControls();
        if (!controls.length) {
          return;
        }
        var first = controls.get(0);
        var last = controls.get(controls.length - 1);
        if (e.shiftKey && document.activeElement === first) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    });
  });
})(jQuery);
