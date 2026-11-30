# frozen_string_literal: true

module Idea
  class Engine < ::Rails::Engine

    initializer :idea_i18n do |app|
      app.config.i18n.load_path += Dir[Idea::Engine.root.join('config', 'locales', '**', '*.yml')]
    end

    initializer :idea_extend_navigation do |_app|
      Idea::ExtNavigation.add_navigation_xml_to_existing_tree
    end

    initializer :idea_restfully_manageable do |app|
      app.config.x.restfully_manageable.view_paths << Idea::Engine.root.join('app', 'views')
    end

    # Runs once the application is initialized (the core has written the theme addons file)
    config.after_initialize do
      # Deferred classic scripts loaded after the application ones (Propshaft serves app/assets/javascripts)
      %w[idea_wizard.js idea_voice.js].each do |script|
        Ekylibre::Plugin.javascripts << script unless Ekylibre::Plugin.javascripts.include?(script)
      end

      # Theme addon: tmp/plugins/theme-addons/themes/tekyla/plugins.scss is imported by the
      # tekyla theme (Dart Sass), the engine stylesheets being in its load paths
      file = Rails.root.join('tmp', 'plugins', 'theme-addons', 'themes', 'tekyla', 'plugins.scss')
      import = '@import "idea/main";'
      if file.exist? && !file.read.include?(import)
        File.open(file, 'a') { |f| f.puts(import) }
      end
    end

  end
end
