# frozen_string_literal: true

# Prepended to `AmazingPrint::Formatter` (see config/initializers/amazing_print.rb)
# to mask the attributes a record keeps out of `#serializable_hash`, such as
# users' password hash, Devise tokens and 2FA secret.
#
# amazing_print otherwise prints every column as is: `ap user` showed those
# secrets, and raised on production records read from a development console,
# where the 2FA secret can't be decrypted.
#
# Like `#inspect` does with filtered attributes, masked attributes keep their
# name and show `nil` when empty. Their raw value is checked, so encrypted
# attributes are never decrypted.
#
# `ap record, raw: true` still prints the record as a plain object.
#
# See:
#   https://github.com/amazing-print/amazing_print/blob/v3.0.0/lib/amazing_print/ext/active_record.rb#L48
#
module AmazingPrintMaskedAttributes
  MASK = "[FILTERED]"

  private

  def awesome_active_record_instance(object)
    return super if @options[:raw]

    serializable = object.serializable_hash
    data = object.attribute_names.to_h do |name|
      value = serializable.fetch(name) do
        MASK unless object.read_attribute_before_type_cast(name).nil?
      end

      [name.to_sym, value]
    end

    [awesome_simple(object.to_s, :active_record_instance), awesome_hash(data)].join(" ")
  end
end
