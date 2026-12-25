# frozen_string_literal: true

require 'English'
require 'fileutils'

module Nest
  ROOT = File.expand_path('../..', __dir__)
  TMP = File.join(ROOT, 'tmp')
  PREFIX = File.join(TMP, 'eli')
  GEMS = File.join(TMP, 'elint')
  GEM_BIN = File.join(GEMS, 'bin')
  NPM_BIN = File.join(PREFIX, 'bin')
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
    @bins = [GEM_BIN]
    build_gem
  end

  def self.npm!
    @bins = [NPM_BIN]
    stage_npm
  end

  def self.both!
    @bins = [GEM_BIN, NPM_BIN]
    build_gem
    stage_npm
  end

  def self.bin_path
    @bins.first
  end

  def self.path(base)
    [*@bins, without_eli(base)].join(':')
  end

  def self.without_eli(base)
    base.split(':').reject { |dir| File.exist?(File.join(dir, 'eli')) }.join(':')
  end

  def self.env
    RUN_ENV
  end

  def self.build_gem
    return if @gem

    FileUtils.mkdir_p(TMP)
    install(build)
    @gem = true
  end

  def self.stage_npm
    return if @npm

    FileUtils.mkdir_p(TMP)
    stage(pack)
    FileUtils.ln_sf(node, File.join(NPM_BIN, 'node'))
    @npm = true
  end

  def self.node
    dir = ENV.fetch('PATH').split(':').find { |d| exe?(File.join(d, 'node')) }
    dir ? File.join(dir, 'node') : stop('no node on the PATH')
  end

  def self.stop(message)
    warn(message)
    exit!(1)
  end

  def self.exe?(file)
    File.file?(file) && File.executable?(file)
  end

  def self.build
    gem = File.join(TMP, 'elint.gem')
    ok = system(env, 'gem', 'build', 'elint.gemspec', '--output', gem, chdir: ROOT)
    stop('gem build failed') unless ok

    gem
  end

  def self.install(gem)
    dirs = ['--install-dir', GEMS, '--bindir', GEM_BIN]
    ok = system(env, 'gem', 'install', '--local', '--no-document', *dirs, gem)
    stop('gem install failed') unless ok
  end

  def self.pack
    tgz = `cd #{ROOT} && npm pack --silent --pack-destination #{TMP}`.strip
    stop('npm pack failed') unless $CHILD_STATUS.success?

    File.join(TMP, tgz)
  end

  def self.stage(tgz)
    system('npm', 'install', '-g', '--silent', '--prefix', PREFIX, tgz) || stop('npm install failed')
  end
end
