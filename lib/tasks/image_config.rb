module ImageConfig
  IMAGE = ENV.fetch("IMAGE", "#{Rails.application.class.module_parent_name.downcase}:latest")
end
