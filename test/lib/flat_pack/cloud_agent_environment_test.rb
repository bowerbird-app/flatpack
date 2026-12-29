# frozen_string_literal: true

require "test_helper"
require "json"
require "open3"

module FlatPack
  class CloudAgentEnvironmentTest < ActiveSupport::TestCase
    REPOSITORY_DEPENDENCIES = %w[
      github.com/bowerbird-app/RecordingStudio
      github.com/bowerbird-app/RecordingStudio_Internationalization
      github.com/bowerbird-app/RecordingStudio_MCP
      github.com/bowerbird-app/RecordingStudio_Oauth
      github.com/bowerbird-app/RecordingStudio_accessible
      github.com/bowerbird-app/RecordingStudio_admin
      github.com/bowerbird-app/RecordingStudio_api
      github.com/bowerbird-app/RecordingStudio_attachable
      github.com/bowerbird-app/RecordingStudio_cache
      github.com/bowerbird-app/RecordingStudio_icons
      github.com/bowerbird-app/RecordingStudio_logs
      github.com/bowerbird-app/RecordingStudio_metrics
      github.com/bowerbird-app/RecordingStudio_moveable
      github.com/bowerbird-app/RecordingStudio_root_switchable
      github.com/bowerbird-app/RecordingStudio_site_settings
      github.com/bowerbird-app/RecordingStudio_trashable
      github.com/bowerbird-app/RecordingStudio_users
    ].freeze

    test "environment json boots ruby postgres redis and the dummy app" do
      config = JSON.parse(root.join(".cursor/environment.json").read)

      assert_equal "bash /agent/repos/flatpack/.cursor/cloud-agent-base-install.sh", config.fetch("baseInstall")
      assert_equal "bash /agent/repos/flatpack/.cursor/cloud-agent-install.sh", config.fetch("install")
      assert_equal "bash /agent/repos/flatpack/.cursor/cloud-agent-start.sh", config.fetch("start")
      assert_equal [{"name" => "dummy", "port" => 3000}], config.fetch("ports")
      assert_equal REPOSITORY_DEPENDENCIES, config.fetch("repositoryDependencies")

      base_install = root.join(".cursor/cloud-agent-base-install.sh").read
      install = root.join(".cursor/cloud-agent-install.sh").read
      start = root.join(".cursor/cloud-agent-start.sh").read

      assert_includes base_install, "ruby-3.3.14"
      assert_includes base_install, "postgresql-16="
      assert_includes base_install, "redis-server="
      assert_includes install, "bundle install"
      assert_includes install, "rails db:prepare"
      assert_includes install, "ALTER USER postgres WITH PASSWORD 'postgres'"
      assert_includes start, "tmux has-session -t flatpack-dev"
      assert_includes start, "bin/dev"

      [base_install_path, install_path, start_path].each do |script|
        _output, status = Open3.capture2e("bash", "-n", script.to_s)
        assert_predicate status, :success?, "#{script.basename} failed bash -n"
      end
    end

    private

    def root
      FlatPack::Engine.root
    end

    def base_install_path
      root.join(".cursor/cloud-agent-base-install.sh")
    end

    def install_path
      root.join(".cursor/cloud-agent-install.sh")
    end

    def start_path
      root.join(".cursor/cloud-agent-start.sh")
    end
  end
end
