#!/usr/bin/env ruby

require 'digest'

if ARGV.length != 2
  puts "Usage: 10-password_cracked.rb HASHED_PASSWORD DICTIONARY_FILE"
  exit 1
end

hashed_password, dictionary_file = ARGV

File.foreach(dictionary_file) do |line|
  password = line.chomp
  computed_hash = Digest::SHA256.hexdigest(password)

  if computed_hash == hashed_password
    puts "Password found: #{password}"
    exit 0
  end
end

puts "Password not found in dictionary."