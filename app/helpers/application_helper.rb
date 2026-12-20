module ApplicationHelper
  def app_name
    ENV.fetch("APP_NAME", "CampusFound")
  end

  def field_error_id(object, attribute)
    "#{object.model_name.param_key}_#{attribute}_error"
  end

  def field_aria(object, attribute)
    return {} unless object.errors[attribute].any?

    {
      invalid: true,
      describedby: field_error_id(object, attribute)
    }
  end

  def field_error(object, attribute)
    message = object.errors.full_messages_for(attribute).first
    return if message.blank?

    tag.p(
      message,
      id: field_error_id(object, attribute),
      class: "field__error",
      data: { field_error_for: "#{object.model_name.param_key}_#{attribute}" }
    )
  end
end
