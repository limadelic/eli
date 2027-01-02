# frozen_string_literal: true

require 'English'
require 'fileutils'

module Nest
  ROOT = File.expand_path('../..', __dir__)
  TMP = File.join(ROOT, 'tmp')
  SPEC = File.join(ROOT, 'elint.gemspec')
  VERSION = Gem::Specification.load(SPEC).version.to_s
  GEMS = File.join(TMP, 'elint', VERSION)
  GEM_BIN = File.join(GEMS, 'bin')
  COVER = File.join(__dir__, 'cover.rb')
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

    turn
    install(build)
    cover_gem if cover?
    @gem = true
  end

  def self.cover?
    ENV.key?('COVERAGE')
  end

  def self.cover
    return {} unless cover?

    { 'RUBYOPT' => "-r#{COVER}" }
  end

  def self.cover_gem
    dirs = ['--install-dir', GEMS, '--bindir', GEM_BIN]
    args = %w[gem install --no-document -v 1.3.3] + dirs + ['simplecov']
    ok = system(env, *args)
    stop('simplecov install failed') unless ok
  end

  def self.turn
    FileUtils.mkdir_p(TMP)
    @lock ||= File.open(File.join(TMP, 'cuke.lock'), 'w')
    @lock.flock(File::LOCK_EX)
  end

  def self.path(base)
    [GEM_BIN, without_eli(base)].join(':')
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
