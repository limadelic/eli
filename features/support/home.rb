# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

module Home
  def run(args)
    output, status = Open3.capture2e(run_env, "eli #{args}", chdir: workdir)
    @status = status.exitstatus
    output.force_encoding(Encoding::UTF_8)
  end

  def run_env
    { 'HOME' => @home_env || home, 'PATH' => search_path }.merge(Nest.env, lc_env)
  end

  def lc_env
    @locale ? { 'LC_ALL' => @locale } : {}
  end

  def search_path
    Nest.path(ENV.fetch('PATH'))
  end

  def home
    @home
  end

  def workdir
    @cwd || File.join(home, '.claude', 'skills')
  end

  def fresh_home
    @home = File.realpath(Dir.mktmpdir)
    FileUtils.mkdir_p(workdir)
  end
end
