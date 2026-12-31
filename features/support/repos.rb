# frozen_string_literal: true

require 'fileutils'
require 'tmpdir'
require_relative 'nest'
require_relative 'repo'
require_relative 'tongues'

module Repos
  TAG = '@repo:'
  CODE = (1..20).map { |n| "x#{n} = #{n}\n" }.join
  OTHER = (1..12).map { |n| "y#{n} = #{n * 2}\n" }.join
  WRAPPED = "module Moon\n#{CODE.lines.map { |line| "  #{line}" }.join}end\n"

  STATES = {
    'moved' => lambda { |r|
      r.init('main').commit('old.rb', CODE).start('wip')
        .move('old.rb', 'b/new.rb', WRAPPED)
    },
    'gitmv' => lambda { |r|
      r.init('main').commit('old.rb', CODE).start('wip')
        .move('old.rb', 'b/new.rb')
    },
    'twosteps' => lambda { |r|
      r.init('main').commit('old.rb', CODE).start('wip')
        .move('old.rb', 'b/new.rb')
        .commit('b/new.rb', WRAPPED)
    },
    'twoprs' => lambda { |r|
      r.init('main').commit('old.rb', CODE).move('old.rb', 'b/new.rb')
        .start('wip').commit('b/new.rb', WRAPPED)
    },
    'split' => lambda { |r|
      r.init('main').commit('big.rb', CODE).start('wip')
        .commit('big.rb', CODE.lines.first(10).join)
        .commit('part.rb', CODE.lines.last(10).join)
    },
    'newfile' => lambda { |r|
      r.init('main').commit('gone.rb', OTHER).start('wip')
        .remove('gone.rb').commit('new.rb', CODE)
    },
    'moonmars' => lambda { |r|
      r.init('main').branch('done', 51).branch('moon', 3)
        .branch('wip', 3).on('wip')
        .commit('.eli.yml', "branches: [mars]\n")
    },
    'onmoon' => lambda { |r|
      r.init('main').branch('wip', 3).branch('moon', 3).on('moon')
    },
    'moon' => lambda { |r|
      r.init('main').branch('done', 51).branch('moon', 3)
        .branch('wip', 3).on('wip')
    },
    'detached' => ->(r) { r.init('main').branch('wip', 3).on('wip').detach },
    'bigwip' => ->(r) { r.init('main').branch('wip', 101, 5050).on('wip') },
    'sol' => lambda { |r|
      r.init('main').tag('main').commit('b.md', "b\n")
        .branch('wip', 101, 5050, 'heads/main').on('wip')
    },
    'bigdone' => lambda { |r|
      r.init('main').branch('done', 101, 5050).branch('wip', 3).on('wip')
    },
    'smalldone' => lambda { |r|
      r.init('main').branch('done', 3).branch('wip', 3).on('wip')
    },
    'staledone' => lambda { |r|
      r.init('main').at_main('done').remote('done', 3)
        .branch('wip', 3).on('wip')
    },
    'ci' => lambda { |r|
      r.init('wip').remote('main', 1, 1, 'wip')
        .remote('done', 18, 225, 'origin/main')
    },
    'clean' => ->(r) { r.init('main').branch('wip', 3).on('wip') },
    'stalemain' => lambda { |r|
      r.init('main').remote('main', 1).branch('wip', 101, 5000, 'origin/main')
        .on('wip')
    },
    'nomain' => ->(r) { r.init('wip') }
  }.merge(Tongues::STATES).freeze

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
    @root ||= begin
      dir = Dir.mktmpdir('repos')
      at_exit { FileUtils.remove_entry(dir) }
      dir
    end
  end

  def self.copy(home, dir)
    skills = File.join(home, '.claude', 'skills')
    FileUtils.mkdir_p(skills)
    FileUtils.cp_r(File.join(dir, '.'), skills)
  end
end
