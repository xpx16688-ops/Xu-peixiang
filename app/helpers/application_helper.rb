module ApplicationHelper
  def app_name
    ENV.fetch("APP_NAME", "CampusFound")
  end
end
