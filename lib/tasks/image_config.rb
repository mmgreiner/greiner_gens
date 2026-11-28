module ImageConfig
  def self.name
    ENV["IMAGE"] || default_name
  end

  def self.tag(version = ENV.fetch("IMAGE_TAG", "latest"))
    "#{name}:#{version}"
  end

  def self.container
    default_name + "-web"
  end

  def self.default_name
    app = Rails.application.class.module_parent_name.underscore  # DeutschKurs -> deutsch_kurs
    app.tr("_", "-")                                             # Docker-friendly
  end
  private_class_method :default_name
end
