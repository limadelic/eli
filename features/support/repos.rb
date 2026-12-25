# frozen_string_literal: true

require 'fileutils'
require 'tmpdir'
require_relative 'nest'
require_relative 'repo'

module Repos
  TAG = '@repo:'

  STATES = {
    'wip' => ->(r) { r.init('main').branch('wip', 3).on('wip') },
    'moonmars' => lambda { |r|
      r.init('main').branch('done', 51).branch('moon', 3).branch('wip', 3).on('wip')
        .commit('.eli.yml', "branches: [mars]\n")
    },
    'onmoon' => ->(r) { r.init('main').branch('wip', 3).branch('moon', 3).on('moon') },
    'moon' => ->(r) { r.init('main').branch('done', 51).branch('moon', 3).branch('wip', 3).on('wip') },
    'detached' => ->(r) { r.init('main').branch('wip', 3).on('wip').detach },
    'bigwip' => ->(r) { r.init('main').branch('wip', 101, 5050).on('wip') },
    'bigwipdone' => ->(r) { r.init('main').branch('done', 51).branch('wip', 101, 5050).on('wip') },
    'bigdone' => ->(r) { r.init('main').branch('done', 101, 5050).branch('wip', 3).on('wip') },
    'smalldone' => ->(r) { r.init('main').branch('done', 3).branch('wip', 3).on('wip') },
    'evendone' => ->(r) { r.init('main').at_main('done').branch('wip', 3).on('wip') },
    'stalemain' => ->(r) { r.init('main').remote('main', 60).branch('wip', 60, 60, 'origin/main').on('wip') },
    'staledone' => ->(r) { r.init('main').at_main('done').remote('done', 3).branch('wip', 3).on('wip') },
    'ci' => ->(r) { r.init('wip').remote('main', 1, 1, 'wip').remote('done', 18, 225, 'origin/main') },
    'nomain' => ->(r) { r.init('wip') }
  }.freeze

  def self.install(home, tags)
    tag = tags.find { |name| name.start_with?(TAG) }
    copy(home, state(tag.delete_prefix(TAG))) if tag
  end

  def self.state(name)
    Nest.stop("unknown repo tag #{TAG}#{name}") unless STATES.key?(name)
    built[name] ||= build(name)
  end

  def self.built
    @built ||= {}
  end

  def self.build(name)
    dir = File.join(root, name)
    FileUtils.mkdir_p(dir)
    STATES.fetch(name).call(Repo.new(dir))
    dir
  end

  def self.root
    @root ||= Dir.mktmpdir('repos').tap { |dir| at_exit { FileUtils.remove_entry(dir) } }
  end

  def self.copy(home, dir)
    skills = File.join(home, '.claude', 'skills')
    FileUtils.mkdir_p(skills)
    FileUtils.cp_r(File.join(dir, '.'), skills)
  end
end
