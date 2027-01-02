# frozen_string_literal: true

require 'English'
require_relative 'home'
require_relative 'nest'
require_relative 'readme'

module Hooks
end

World(Home)

Before do |scenario|
  fresh_home
  Nest.gem!
  Repos.install(home, scenario.source_tag_names)
  Globals.install(home, scenario.source_tag_names)
  Fixtures.install(home, scenario.source_tag_names, scenario.location.file)
  Modes.install(home, scenario.source_tag_names)
  Readme.install(home, scenario.source_tag_names)
end

After do |scenario|
  Modes.restore(home, scenario.source_tag_names)
  FileUtils.chmod_R('u+rwx', home, force: true)
  FileUtils.remove_entry(home)
  FileUtils.rm_f(pwd_file)
end
