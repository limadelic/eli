# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

module Home
  def run(args)
    output, status = Open3.capture2e(run_env, "eli #{args}", chdir: workdir)
    @status = status.exitstatus
    @path = nil
    output
  end

  def run_env
    { 'HOME' => @home_env || home, 'PATH' => search_path }.merge(Nest.env)
  end

  def search_path
    @path || Nest.path(ENV.fetch('PATH'))
  end

  def home
    @home
  end

  def workdir
    @cwd || File.join(home, '.claude', 'skills')
  end

  def fresh_home
    @home = Dir.mktmpdir
    FileUtils.mkdir_p(workdir)
  end
end
