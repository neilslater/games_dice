# frozen_string_literal: true

require 'simplecov'

SimpleCov.start do
  enable_coverage :branch
  cover 'lib/**/*.rb'
  coverage_dir 'coverage/ruby'
  merging false
  minimum_coverage line: 95, branch: 95
end
