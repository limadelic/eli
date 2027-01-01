# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

module Home
  def shell(line)
    script = "#{line}\npwd > '#{pwd_file}'"
    output, = Open3.capture2e(run_env, 'bash', '-c', script, chdir: workdir)
    output.force_encoding(Encoding::UTF_8)
  end

  def run_env
    { 'HOME' => home, 'PATH' => search_path }.merge(Nest.env).merge(Nest.cover)
  end

  def search_path
    Nest.path(ENV.fetch('PATH'))
  end

  def home
    @home
  end

  def pwd_file
    "#{home}.pwd"
  end

  def workdir
    return File.read(pwd_file).chomp if File.exist?(pwd_file)

    File.join(home, '.claude', 'skills')
  end

  def fresh_home
    @home = File.realpath(Dir.mktmpdir)
    FileUtils.mkdir_p(File.join(home, '.claude', 'skills'))
  end
end
