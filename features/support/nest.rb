# frozen_string_literal: true

require 'fileutils'

module Nest
  ROOT = File.expand_path('../..', __dir__)
  TMP = File.join(ROOT, 'tmp')
  PREFIX = File.join(TMP, 'eli')
  GEMS = File.join(TMP, 'elint')

  def self.nest
    ruby? ? ruby : npm
  end

  def self.ruby?
    ENV['ELI'] == 'ruby'
  end

  def self.bin_path
    File.join(ruby? ? GEMS : PREFIX, 'bin')
  end

  def self.env
    return {} unless ruby?

    {
      'GEM_PATH' => GEMS,
      'RUBYOPT' => nil,
      'BUNDLE_GEMFILE' => nil,
      'BUNDLE_BIN_PATH' => nil
    }
  end

  def self.ruby
    FileUtils.mkdir_p(TMP)
    install(build)
    ENV['PATH'] = "#{bin_path}:#{ENV.fetch('PATH')}"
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

  def self.npm
    FileUtils.mkdir_p(TMP)
    stage(pack)
    ENV['PATH'] = "#{File.join(PREFIX, 'bin')}:#{ENV.fetch('PATH')}"
  end

  def self.pack
    tgz = `cd #{ROOT} && npm pack --silent --pack-destination #{TMP}`.strip
    raise 'npm pack failed' unless $CHILD_STATUS.success?

    File.join(TMP, tgz)
  end

  def self.stage(tgz)
    system('npm', 'install', '-g', '--silent', '--prefix', PREFIX, tgz) || raise('npm install failed')
  end

  def self.npm_second
    return if @npm_second

    stage(pack)
    ENV['PATH'] = [bin_path, File.join(PREFIX, 'bin'), *ENV.fetch('PATH').split(':')].uniq.join(':')
    @npm_second = true
  end
end
