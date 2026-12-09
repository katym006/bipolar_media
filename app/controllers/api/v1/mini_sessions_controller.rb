module Api
  module V1
    class MiniSessionsController < ApplicationController
      def show
        response.headers["Cache-Control"] = "no-store"

        if user_signed_in?
          render json: { csrf_token: form_authenticity_token }
        else
          render json: { error: "authentication_required" }, status: :unauthorized
        end
      end
    end
  end
end
