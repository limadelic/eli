# frozen_string_literal: true

require 'fileutils'

module Nest
  ROOT = File.expand_path('../..', __dir__)
  TMP = File.join(ROOT, 'tmp')
  PREFIX = File.join(TMP, 'eli')
  GEMS = File.join(TMP, 'elint')

  def self.gem!
    @mode = :gem
    return if @gem

    FileUtils.mkdir_p(TMP)
    install(build)
    @gem = true
  end

  def self.npm!
    @mode = :npm
    return if @npm

    FileUtils.mkdir_p(TMP)
    stage(pack)
    @npm = true
  end

  def self.path(base)
    "#{bin_path}:#{base}"
  end

  def self.bin_path
    File.join(@mode == :gem ? GEMS : PREFIX, 'bin')
  end

  def self.env
    return {} unless @mode == :gem

    {
      'GEM_PATH' => GEMS,
      'RUBYOPT' => nil,
      'BUNDLE_GEMFILE' => nil,
      'BUNDLE_BIN_PATH' => nil
    }
  end

  def self.build
    gem = File.join(TMP, 'elint.gem')
    ok = system('gem', 'build', 'elint.gemspec', '--output', gem, chdir: ROOT)
    raise 'gem build failed' unless ok

    gem
  end

  def self.install(gem)
    dirs = ['--install-dir', GEMS, '--bindir', bin_path]
    ok = system('gem', 'install', '--local', '--no-document', *dirs, gem)
    raise 'gem install failed' unless ok
  end

  def self.pack
    tgz = `cd #{ROOT} && npm pack --silent --pack-destination #{TMP}`.strip
    raise 'npm pack failed' unless $CHILD_STATUS.success?

    File.join(TMP, tgz)
  end

  def self.stage(tgz)
    system('npm', 'install', '-g', '--silent', '--prefix', PREFIX, tgz) || raise('npm install failed')
  end
end
