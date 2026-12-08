# backtick_javascript: true

require 'corelib/marshal'

# CRuby marks keyword-argument hashes passed through DRb (ruby2_keywords) with a
# "K" ivar, e.g. `remote.foo(1, bar: 2)`. Opal's Marshal only skips "E"
# (encoding) and fails with "'K' is not allowed as an instance variable name",
# so skip "K" as well.
class Marshal::ReadBuffer
  def read_primitive_with_ivars
    object = read

    primitive_ivars = read_hash(cache: false)

    if primitive_ivars.any? && object.is_a?(String)
      object = `new String(object)`
    end

    primitive_ivars.each do |name, value|
      next if name == 'E' || name == 'K'
      object.instance_variable_set(name, value)
    end

    object
  end
end
