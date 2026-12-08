class ArticleCoverUploader < CarrierWave::Uploader::Base
  storage :file

  def store_dir
    "uploads/articles/#{model.id}/cover"
  end

  def extension_allowlist
    %w[jpg jpeg png]
  end

  def content_type_allowlist
    %w[image/jpeg image/png]
  end

  def size_range
    1..10.megabytes
  end
end
