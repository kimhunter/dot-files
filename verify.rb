#!/usr/bin/env ruby
# frozen_string_literal: true

# Suggest aliases you could have used for the command you just ran.
#
# Usage: verify.rb "<output of `alias`>" "<output of `history 1`>"
#
# Called by verify_not_alias() in bashrc. Exits silently unless one of
# your aliases expands to exactly the command you just typed.

RED   = "\e[31m"
GREEN = "\e[32m"
RESET = "\e[0m"

aliases  = ARGV[0].to_s.split("\n").grep(/^alias/)
last_cmd = ARGV[1].to_s.split("\n").first.to_s[/\s+\d+\s+(.*)/, 1]

exit if last_cmd.nil? || last_cmd.empty?

matching = aliases.select do |al|
  cmd = al[/.*='(.*)'$/, 1] || al[/.*="(.*)"$/, 1]
  # Match only whole commands, so alias g='git' doesn't match "github ...".
  cmd && (last_cmd == cmd || last_cmd.start_with?("#{cmd} "))
end

exit if matching.empty?

puts
puts "#{RED}*** Become more pro! Could've used these aliases:#{RESET}"
matching.each { |m| puts "#{GREEN}#{m}#{RESET}" }
