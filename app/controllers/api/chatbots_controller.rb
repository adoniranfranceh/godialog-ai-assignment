class Api::ChatbotsController < Api::ApplicationController
  before_action :set_chatbot, only: %i[show update destroy]
  before_action :authorize_chatbot_management, only: %i[show update destroy]

  def index
    @chatbots = current_user.admin? ? Chatbot.all : current_user.chatbots
    render json: @chatbots
  end

  def create
    @chatbot = current_user.chatbots.build(chatbot_params)

    if @chatbot.save
      render json: @chatbot, status: :created
    else
      render json: @chatbot.errors.full_messages, status: :unprocessable_entity
    end
  end

  def show
    render json: @chatbot
  end

  def update
    if @chatbot.update(chatbot_params)
      render json: @chatbot
    else
      render json: @chatbot.errors.full_messages, status: :unprocessable_entity
    end
  end

  def destroy
    @chatbot.destroy
    head :no_content
  end

  private

  def set_chatbot
    @chatbot = Chatbot.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Chatbot not found" }, status: :not_found
  end

  def authorize_chatbot_management
    return true if current_user.admin?

    unless @chatbot.user == current_user
      render json: { error: "Forbidden. You do not own this chatbot." }, status: :forbidden
      return false
    end
    true
  end

  def chatbot_params
    params.require(:chatbot).permit(:name, :greeting, rules: {})
  end
end
