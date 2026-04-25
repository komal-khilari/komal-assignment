# frozen_string_literal: true

require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.server_timing = true
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.action_controller.raise_on_missing_callback_actions = true
  config.hosts.clear if defined?(config.hosts)
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE", "dev_" * 20 + "salary_mgmt_poc_key_change_in_prod")
  config.action_mailer.delivery_method = :test
  config.action_mailer.perform_caching = false
end
