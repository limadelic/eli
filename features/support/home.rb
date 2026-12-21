# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'

module Home
  def run(args)
    output, status = Open3.capture2e({ 'HOME' => @home_env || home }, "eli #{args}", chdir: workdir)
    @status = status.exitstatus
    output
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
