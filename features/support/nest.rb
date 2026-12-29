# frozen_string_literal: true

require 'English'
require 'fileutils'

module Nest
  ROOT = File.expand_path('../..', __dir__)
  TMP = File.join(ROOT, 'tmp')
  GEMS = File.join(TMP, 'elint')
  GEM_BIN = File.join(GEMS, 'bin')
  RUN_ENV = {
    'GEM_HOME' => GEMS,
    'GEM_PATH' => GEMS,
    'RUBYOPT' => nil,
    'BUNDLER_SETUP' => nil,
    'BUNDLER_VERSION' => nil,
    'BUNDLE_GEMFILE' => nil,
    'BUNDLE_LOCKFILE' => nil,
    'BUNDLE_BIN_PATH' => nil
  }.freeze

  def self.gem!
    return if @gem

    FileUtils.mkdir_p(TMP)
    turn
    install(build)
    @gem = true
  end

  def self.turn
    @lock ||= File.open(File.join(TMP, 'cuke.lock'), 'w')
    @lock.flock(File::LOCK_EX)
  end

  def self.path(base)
    [GEM_BIN, __dir__, without_eli(base)].join(':')
  end

  def self.without_eli(base)
    dirs = base.split(':')
    dirs.reject { |dir| File.exist?(File.join(dir, 'eli')) }.join(':')
  end

  def self.env
    RUN_ENV
  end

  def self.stop(message)
    warn(message)
    exit!(1)
  end

  def self.build
    gem = File.join(TMP, 'elint.gem')
    args = ['gem', 'build', 'elint.gemspec', '--output', gem]
    ok = system(env, *args, chdir: ROOT)
    stop('gem build failed') unless ok

    gem
  end

  def self.install(gem)
    dirs = ['--install-dir', GEMS, '--bindir', GEM_BIN]
    ok = system(env, 'gem', 'install', '--local', '--no-document', *dirs, gem)
    stop('gem install failed') unless ok
  end
end
