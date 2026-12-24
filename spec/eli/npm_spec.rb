require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Npm do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      example.run
    end
  end

  def folder(name)
    File.join(@dir, name).tap { |dir| FileUtils.mkdir_p(dir) }
  end

  def script(dir, name)
    path = File.join(dir, name)
    File.write(path, "#!/bin/sh\n")
    File.chmod(0o755, path)
  end

  def js(dir)
    script(dir, 'eli.js')
    File.symlink(File.join(dir, 'eli.js'), File.join(dir, 'eli'))
  end

  it 'execs the npm eli, past a ruby eli, with the words as typed' do
    ruby = folder('ruby')
    npm = folder('npm')
    script(ruby, 'eli')
    js(npm)
    run = described_class.new(%w[SKILL.md], [ruby, npm].join(':'))

    expect(run).to receive(:exec).with([File.join(npm, 'eli'), 'eli'], 'SKILL.md')
    run.run
  end

  it 'starts the npm eli with no words, in a folder with a space' do
    npm = folder('my npm')
    File.write(File.join(npm, 'eli.js'), "#!/bin/sh\nexit 7\n")
    File.chmod(0o755, File.join(npm, 'eli.js'))
    File.symlink(File.join(npm, 'eli.js'), File.join(npm, 'eli'))
    run = described_class.new([], npm)

    pid = fork { run.run rescue exit!(99) }
    _, status = Process.wait2(pid)
    expect(status.exitstatus).to eq 7
  end

  it 'skips a js eli that is not executable' do
    lame = folder('lame')
    npm = folder('npm')
    js(lame)
    File.chmod(0o644, File.join(lame, 'eli.js'))
    js(npm)
    run = described_class.new(%w[x], [lame, npm].join(':'))

    expect(run).to receive(:exec).with([File.join(npm, 'eli'), 'eli'], 'x')
    run.run
  end

  it 'raises when no npm eli is on the PATH' do
    ruby = folder('ruby')
    script(ruby, 'eli')

    expect { described_class.new(%w[x], ruby).run }
      .to raise_error(Eli::Error, 'no npm eli on the PATH')
  end
end
