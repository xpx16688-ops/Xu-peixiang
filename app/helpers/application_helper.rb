module ApplicationHelper
  def app_name
    ENV.fetch("APP_NAME", "CampusFound")
  end

  def field_error_id(object, attribute)
    "#{object.model_name.param_key}_#{attribute}_error"
  end

  def field_aria(object, attribute, extra_attributes: [])
    attributes = [ attribute, *extra_attributes ]
    return {} unless attributes.any? { |name| object.errors[name].any? }

    {
      invalid: true,
      describedby: field_error_id(object, attribute)
    }
  end

  def field_error(object, attribute, extra_attributes: [])
    messages = [ attribute, *extra_attributes ]
               .flat_map { |name| object.errors.full_messages_for(name) }
               .uniq
    return if messages.empty?

    tag.p(
      messages.join(" "),
      id: field_error_id(object, attribute),
      class: "field__error",
      data: { field_error_for: "#{object.model_name.param_key}_#{attribute}" }
    )
  end
end
