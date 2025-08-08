
class Api::V1::StatesController < ApplicationController
  def index
    @states = State.all
    render json: @states
  end

  def create
    begin
      State.create!(state_params)
      render json: { message: I18n.t('flash.created', attribute: State.model_name.human) }, status: :created
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def show
    @state = State.find_by_id(params[:id])
    return render json: { error: I18n.t('flash.not_found', attribute: State.model_name.human) }, status: :not_found if @state.nil?
    render json: @state.as_json(only: [:name, :description])
  end

  def update
    begin
      @state = State.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: State.model_name.human) }, status: :not_found if @state.nil?

      @state.update!(state_params)
      render json: { message: I18n.t('flash.updated', attribute: State.model_name.human) }, status: :ok
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def destroy
    begin
      @state = State.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: State.model_name.human) }, status: :not_found if @state.nil?
      return render json: { error: I18n.t('flash.not_deleted', attribute: State.model_name.human) }, status: :unprocessable_entity unless removable_state?
      @state.destroy
      head :no_content
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def state_params
    return params.expect(state: [ :name, :description ]) if params[:action] == 'update'
    params.expect(states: [[:name, :description]])
  end

  def removable_state?
    return false if @state.nil? || @state.name.nil?
    @state.balance_transactions.empty? && !Settings.states.include?(@state.name)
  end
end
