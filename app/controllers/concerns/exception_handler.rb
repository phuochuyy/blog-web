module ExceptionHandler
  extend ActiveSupport::Concern

  included do
    # Handle common exceptions
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
    rescue_from ActionController::ParameterMissing, with: :parameter_missing
    rescue_from ActionController::InvalidAuthenticityToken, with: :invalid_authenticity_token
    rescue_from StandardError, with: :handle_standard_error

    # Custom error handling methods
    private

    def record_not_found(exception)
      logger.error "Record not found: #{exception.message}"
      respond_to do |format|
        format.html { render 'errors/not_found', status: :not_found }
        format.json { render json: { error: 'Record not found' }, status: :not_found }
      end
    end

    def record_invalid(exception)
      logger.error "Record invalid: #{exception.message}"
      respond_to do |format|
        format.html { redirect_back(fallback_location: root_path, alert: 'Invalid data provided') }
        format.json { render json: { error: 'Invalid data', details: exception.record.errors }, status: :unprocessable_entity }
      end
    end

    def parameter_missing(exception)
      logger.error "Parameter missing: #{exception.message}"
      respond_to do |format|
        format.html { redirect_back(fallback_location: root_path, alert: 'Required parameter missing') }
        format.json { render json: { error: 'Required parameter missing' }, status: :bad_request }
      end
    end

    def invalid_authenticity_token(exception)
      logger.error "Invalid authenticity token: #{exception.message}"
      respond_to do |format|
        format.html { redirect_to new_user_session_path, alert: 'Session expired. Please sign in again.' }
        format.json { render json: { error: 'Invalid authenticity token' }, status: :forbidden }
      end
    end

    def handle_standard_error(exception)
      logger.error "Standard error: #{exception.message}"
      logger.error exception.backtrace.join("\n")
      
      # In production, don't expose internal errors
      if Rails.env.production?
        respond_to do |format|
          format.html { render 'errors/internal_server_error', status: :internal_server_error }
          format.json { render json: { error: 'Internal server error' }, status: :internal_server_error }
        end
      else
        # In development, show the actual error
        raise exception
      end
    end
  end
end
