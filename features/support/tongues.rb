# frozen_string_literal: true

module Tongues
  PERL = 'perl'
  PY = 'python3'

  STATES = {
    'perlstring' => lambda { |r|
      r.init('main').commit('run.sh', "run = \"#{PERL} -e 1\"\n")
    },
    'heredoc' => lambda { |r|
      r.init('main').commit('run.sh', "#{PY} <<EOF\n")
    },
    'rules' => lambda { |r|
      r.init('main').commit('CLAUDE.md', "- No python, use node or ruby\n")
    }
  }.freeze
end
