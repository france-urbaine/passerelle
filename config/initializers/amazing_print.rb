# frozen_string_literal: true

# amazing_print is only bundled in development and test.
if defined?(AmazingPrint::Formatter)
  require "extras/amazing_print_masked_attributes"

  AmazingPrint::Formatter.prepend(AmazingPrintMaskedAttributes)
end
