class Api::V1::ProvidersController < ApplicationController
  def index
    @providers = Provider.all
    render json: @providers
  end

  def create
    begin
      Provider.create!(provider_params)
      render json: { message: I18n.t('flash.created', attribute: Provider.model_name.human) }, status: :created
    rescue => e
      render json: e.record.errors, status: :unprocessable_entity
    end
  end

  def show
    @provider = Provider.find_by_id(params[:id])
    return render json: { error: I18n.t('flash.not_found', attribute: Provider.model_name.human) }, status: :not_found if @provider.nil?
    render json: @provider.as_json(only: [:name, :description])
  end

  def update
    begin
      @provider = Provider.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: Provider.model_name.human) }, status: :not_found if @provider.nil?

      @provider.update!(provider_params)
      render json: { message: I18n.t('flash.updated', attribute: Provider.model_name.human) }, status: :ok
    rescue => e
      render json: e.record.errors, status: :unprocessable_entity
    end
  end

  def destroy
    begin
      @provider = Provider.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: Provider.model_name.human) }, status: :not_found if @provider.nil?
      return render json: { error: I18n.t('flash.not_deleted', attribute: Provider.model_name.human) }, status: :unprocessable_entity unless removable_provider?
      @provider.destroy
      head :no_content
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private
  def provider_params
    return params.expect(provider: [:name, :description]) if params[:action] == 'update'
    params.expect(providers: [[:name, :description]])
  end

  def removable_provider?
    return false if @provider.nil? || @provider.try(:name).nil?
    @provider.provider_types.empty?
  end
end
