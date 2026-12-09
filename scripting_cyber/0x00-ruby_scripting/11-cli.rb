#!/usr/bin/env ruby

require 'optparse'

TASKS_FILE = 'tasks.txt'

tasks = File.exist?(TASKS_FILE) ? File.readlines(TASKS_FILE, chomp: true) : []

parser = OptionParser.new do |opts|
  opts.banner = "Usage: cli.rb [options]"

  opts.on("-a", "--add TASK", "Add a new task") do |task|
    tasks << task
    File.write(TASKS_FILE, tasks.join("\n") + "\n")
    puts "Task '#{task}' added."
  end

  opts.on("-l", "--list", "List all tasks") do
    tasks.each_with_index do |task, index|
      puts "#{index + 1}. #{task}"
    end
  end

  opts.on("-r", "--remove INDEX", Integer, "Remove a task by index") do |index|
    if index.between?(1, tasks.length)
      removed_task = tasks.delete_at(index - 1)
      File.write(TASKS_FILE, tasks.map { |task| "#{task}\n" }.join)
      puts "Task '#{removed_task}' removed."
    else
      puts "Invalid task index."
    end
  end

  opts.on("-h", "--help", "Show help") do
    puts opts
    exit
  end
end

if ARGV.empty?
  puts parser
else
  parser.parse!
end
