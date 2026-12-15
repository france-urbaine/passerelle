# frozen_string_literal: true

require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Secrets come from environment variables set on each Clever Cloud
  # application, never from a credentials file that developers or CI could
  # decrypt (see docs/production_secrets.md).
  #
  # ENV.fetch fails at boot when one is missing: the deployment fails and
  # Clever Cloud keeps the previous instances running.
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE")

  # Keys for Active Record encryption (users' 2FA secrets).
  # The primary key accepts a comma-separated list to rotate keys:
  # the last one encrypts, all of them decrypt.
  config.active_record.encryption.primary_key         = ENV.fetch("ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY").split(",")
  config.active_record.encryption.deterministic_key   = ENV.fetch("ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY")
  config.active_record.encryption.key_derivation_salt = ENV.fetch("ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT")

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot for better performance and memory savings (ignored by Rake tasks).
  config.eager_load = true

  # Full error reports are disabled.
  config.consider_all_requests_local = false

  # Turn on fragment caching in view templates.
  config.action_controller.perform_caching = true

  # Cache assets for far-future expiry since they are all digest stamped.
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"
  config.asset_host = ENV["RAILS_ASSET_HOST"] if ENV["RAILS_ASSET_HOST"]

  # Specifies the header that your server uses for sending files.
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for Apache
  # config.action_dispatch.x_sendfile_header = "X-Accel-Redirect" # for NGINX
  config.action_dispatch.x_sendfile_header = ENV["RAILS_X_SENDFILE"] if ENV["RAILS_X_SENDFILE"]

  if ENV["CC_INTERNAL_LOCATION"] && ENV["RAILS_X_SENDFILE"]
    internal, external = ENV["CC_INTERNAL_LOCATION"].split(":")
    internal = Rails.root.join(internal.gsub(%r{^/}, ""))

    x_sendfile_header  = ENV.fetch("RAILS_X_SENDFILE")
    x_sendfile_mapping = [[internal, external]]

    config.middleware.swap Rack::Sendfile, Rack::Sendfile, x_sendfile_header, x_sendfile_mapping
  end

  # Store uploaded files on Cellar (see config/storage.yml for options).
  # Its settings come from the environment: fail at boot when one is missing.
  config.active_storage.service = :cellar

  ENV.fetch("CELLAR_ADDON_HOST")
  ENV.fetch("CELLAR_ADDON_KEY_ID")
  ENV.fetch("CELLAR_ADDON_KEY_SECRET")
  ENV.fetch("CELLAR_BUCKET")

  # Assume all access to the app is happening through a SSL-terminating reverse proxy.
  config.assume_ssl = true

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  config.force_ssl = true

  # Skip http-to-https redirect for the default health check endpoint.
  # config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  # Log to STDOUT with the current request id as a default log tag.
  config.log_tags = %i[request_id remote_ip]
  config.logger   = ActiveSupport::TaggedLogging.logger($stdout)

  # Change to "debug" to log everything (including potentially personally-identifiable information!).
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Prevent health checks from clogging up the logs.
  config.silence_healthcheck_path = "/up"

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Replace the default in-process memory cache store with a durable alternative.
  # config.cache_store = :mem_cache_store
  config.cache_store =
    if ENV["REDIS_CACHE_URL"]
      [:redis_cache_store, { url: ENV["REDIS_CACHE_URL"] }]
    else
      [:memory_store, { size: 64.megabytes }]
    end

  # Replace the default in-process and non-durable queuing backend for Active Job.
  # config.active_job.queue_adapter = :resque

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Set host to be used by links generated in mailer templates.
  config.action_mailer.default_url_options = { host: config.x.domain }

  # Specify outgoing SMTP server.
  config.action_mailer.smtp_settings = {
    address:              ENV.fetch("SMTP_ADDRESS"),
    port:                 ENV.fetch("SMTP_PORT").to_i,
    domain:               ENV.fetch("SMTP_DOMAIN", config.x.domain),
    user_name:            ENV.fetch("SMTP_USER_NAME"),
    password:             ENV.fetch("SMTP_PASSWORD"),
    authentication:       :plain,
    enable_starttls_auto: true
  }

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Only use :id for inspections in production.
  config.active_record.attributes_for_inspect = %i[id]

  # Enable DNS rebinding protection and other `Host` header attacks.
  # config.hosts = [
  #   "example.com",     # Allow requests from example.com
  #   /.*\.example\.com/ # Allow requests from subdomains like `www.example.com`
  # ]
  #
  # Skip DNS rebinding protection for the default health check endpoint.
  # config.host_authorization = { exclude: ->(request) { request.path == "/up" } }

  # Add trusted IP from reverse proxy
  # See https://api.rubyonrails.org/classes/ActionDispatch/RemoteIp/GetIp.html#method-i-calculate_ip
  if ENV["CC_REVERSE_PROXY_IPS"].present?
    config.action_dispatch.trusted_proxies = ENV["CC_REVERSE_PROXY_IPS"].split(",").map { |proxy| IPAddr.new(proxy) }
  end

  # Redirect former domains
  #
  config.hosts << ".fiscahub.fr"
  config.middleware.insert_before Rack::Runtime, Rack::Rewrite do
    r301(/.*/, "//#{Rails.application.config.x.domain}$&", host: "fiscahub.fr")
  end
end
