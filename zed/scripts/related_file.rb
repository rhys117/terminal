#!/usr/bin/env ruby
# frozen_string_literal: true

mode, file, row = ARGV
row = row.to_i

def first_existing(paths)
  paths.find { |path| File.exist?(path) }
end

def test_counterpart(file)
  if file.start_with?("test/") && file.end_with?("_test.rb")
    source = file.delete_prefix("test/").delete_suffix("_test.rb")
    first_existing(["app/#{source}.rb", "#{source}.rb", "lib/#{source.delete_prefix('lib/')}.rb"]) || "app/#{source}.rb"
  elsif file.end_with?(".rb")
    "test/#{file.delete_prefix('app/').delete_suffix('.rb')}_test.rb"
  end
end

def action_at(file, row)
  File.readlines(file).first(row).reverse_each do |line|
    return Regexp.last_match(1) if line =~ /^\s*def\s+([a-z_][a-zA-Z0-9_]*[!?]?)/
  end
  nil
end

def def_line(file, action)
  return unless File.exist?(file)

  index = File.readlines(file).index { |line| line =~ /^\s*def\s+#{Regexp.escape(action)}\b/ }
  index && "#{file}:#{index + 1}"
end

def related_counterpart(file, row)
  case file
  when %r{\Aapp/controllers/(.+)_controller\.rb\z}
    resource = Regexp.last_match(1)
    action = action_at(file, row)
    view = action && Dir.glob("app/views/#{resource}/#{action}.*").min
    view || first_existing(["app/helpers/#{resource}_helper.rb"])
  when %r{\Aapp/views/(.+)/_?([^/.]+)\.[^/]+\z}
    resource, action = Regexp.last_match(1), Regexp.last_match(2)
    controller = "app/controllers/#{resource}_controller.rb"
    def_line(controller, action) || first_existing([controller])
  when %r{\Aapp/helpers/(.+)_helper\.rb\z}
    first_existing(["app/controllers/#{Regexp.last_match(1)}_controller.rb"])
  when %r{\Aapp/view_components/(.+)\.rb\z}
    base = Regexp.last_match(1)
    Dir.glob("app/view_components/#{base}.html.*").min || Dir.glob("app/view_components/#{base}/*.html.*").min
  when %r{\Aapp/view_components/(.+?)(?:/[^/]+)?\.html\.[^/]+\z}
    first_existing(["app/view_components/#{Regexp.last_match(1)}.rb"])
  end
end

target = mode == "test" ? test_counterpart(file) : related_counterpart(file, row)
abort "No #{mode} file found for #{file}" unless target

puts target
