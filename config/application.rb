# config/application.rb
require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module NotesApp # Ujisti se, že název modulu odpovídá tvé aplikaci
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1 # Nebo tvá verze Rails

    # Please, add to the `ignore_paths` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`.
    # config.autoload_lib(ignore: %w(assets tasks))

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # === I18n Configuration Starts ===
    # Nastavení cesty k lokalizačním souborům
    config.i18n.load_path += Dir[Rails.root.join('config', 'locales', '**', '*.{rb,yml}')]

    # Povolení dostupných jazyků (můžeš přidat další, např. :en)
    config.i18n.available_locales = [:cs, :en] # Přidáme i angličtinu pro případ

    # Nastavení výchozího jazyka aplikace
    config.i18n.default_locale = :cs
    # === I18n Configuration Ends ===
  end
end