#!/usr/bin/env ruby

require 'open-uri'
require 'uri'
require 'fileutils'
require 'openssl'

if ARGV.length != 2
  puts "Usage: 9-download_file.rb URL LOCAL_FILE_PATH"
  exit 1
end

url = ARGV[0]
local_file_path = ARGV[1]

puts "Downloading file from #{url}..."

uri = URI.parse(url)

FileUtils.mkdir_p(File.dirname(local_file_path))

URI.open(uri, 'rb', ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE) do |remote_file|
  File.open(local_file_path, 'wb') do |local_file|
    IO.copy_stream(remote_file, local_file)
  end
end

puts "File downloaded and saved to #{local_file_path}."