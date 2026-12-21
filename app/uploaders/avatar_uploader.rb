class AvatarUploader < ArticleCoverUploader
  def store_dir
    "uploads/profiles/#{model.id}/avatar"
  end
end
