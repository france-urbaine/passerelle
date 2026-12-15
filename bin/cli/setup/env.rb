# frozen_string_literal: true

require_relative "../base"
require "pathname"

module CLI
  module Setup
    class Env < Base
      def call(*)
        parse_options!(*, arguments_expected: false)

        require "dotenv"

        say "Check for some basic environnement variables"
        setup_ci_parallel
        setup_super_diff

        say ""
        say "✓ All environnement variables are ready !"
        say ""
      end

      def help
        say <<~HEREDOC
          Usage:

              #{bin_prefix('setup')} env

          Check if usefull environment variables have been defined in .env files.
          Prompt user about missing ones.
          \x5
        HEREDOC
      end

      def setup_ci_parallel
        return if variable_exist?("CI_PARALLEL", ".env.test")

        say ""
        say "Would you like to run CI in parallel ?"
        say ""
        say "  [0] No (default)"
        say "  [1] Use parallel_tests"
        say ""

        case ask
        when "1" then add_variable "CI_PARALLEL", true, ".env.test"
        end
      end

      def setup_super_diff
        return if variable_exist?("SUPER_DIFF", ".env.test")

        say ""
        say "Would you like to use SuperDiff ? [Yn]"

        add_variable "SUPER_DIFF", (ask == "Y"), ".env.test"
      end

      private

      def file(file)
        Pathname.new(__dir__).join("../../../", file)
      end

      # Variables already provided by the environment (e.g. by docker-compose)
      # take precedence over .env files: no need to ask for them.
      #
      def variable_exist?(variable, file)
        return true if ENV[variable] && !ENV[variable].empty?

        path = file(file)
        return false unless path.exist?

        vars = Dotenv.parse(path)
        vars.include?(variable) && !vars[variable].empty?
      end

      def add_variable(variable, value, file)
        output = "#{variable}="
        output << format_variable_value(value)

        say "  => puts `#{output}` in #{file}"

        FileUtils.touch(file)

        file(file).open("r+") do |f|
          lines = f.readlines
          lines.last << $RS unless lines.last.nil? || lines.last.end_with?($RS)
          lines << output << $RS

          f.rewind
          f.write lines.join
        end
      end

      def format_variable_value(value)
        case value
        when /^\d+$/, true, false
          value.to_s
        else
          %("#{value}")
        end
      end
    end
  end
end
