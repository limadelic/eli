# frozen_string_literal: true

module Tongues
  PERL = 'perl'
  PY = 'python3'

  STATES = {
    'tongues' => lambda { |r|
      r.init('main').commit('run.sh', "run = \"#{PERL} -e 1\"\n#{PY} <<EOF\n")
    },
    'rules' => lambda { |r|
      r.init('main').commit('CLAUDE.md', "- No python, use node or ruby\n")
    }
  }.freeze
end
