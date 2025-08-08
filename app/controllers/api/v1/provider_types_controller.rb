class Api::V1::ProviderTypesController < ApplicationController
  before_action :check_resources, only: [:create, :update]
  before_action :set_provider_type, only: [:create, :update]

  def index
    @provider_types = ProviderType.all
    render json: @provider_types
  end

  def create
    begin
      ProviderType.create!(provider_type_params)
      render json: { message: I18n.t('flash.created', attribute: ProviderType.model_name.human) }, status: :created
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def show
    @provider_type = ProviderType.find_by_id(params[:id])
    return render json: { error: I18n.t('flash.not_found', attribute: ProviderType.model_name.human) }, status: :not_found if @provider_type.nil?
    render json: @provider_type.as_json(only: [:name, :description, :provider_id])
  end

  def update
    begin
      @provider_type = ProviderType.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: ProviderType.model_name.human) }, status: :not_found if @provider_type.nil?

      puts provider_type_params
      @provider_type.update!(provider_type_params)
      render json: { message: I18n.t('flash.updated', attribute: ProviderType.model_name.human) }, status: :ok
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def destroy
    begin
      @provider_type = ProviderType.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: ProviderType.model_name.human) }, status: :not_found if @provider_type.nil?
      return render json: { error: I18n.t('flash.not_deleted', attribute: ProviderType.model_name.human) }, status: :unprocessable_entity unless removable_provider_type?
      @provider_type.destroy
      head :no_content
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def provider_type_params
    if params[:action] == 'update'
      params.expect(provider_type: [:name, :description, :provider_id])
    else
      params.expect(provider_types: [[:name, :description, :provider_id]])
    end
  end

  def removable_provider_type?
    return false if @provider_type.nil? || @provider_type.try(:name).nil?
    @provider_type.balance_transactions.empty?
  end

  def check_resources
    if (params[:provider_id].blank? || Provider.find_by_id(params[:provider_id]).nil?)
      return render json: { error: 'Provider type is invalid' }, status: :unprocessable_entity
    end

    if params[:action] == 'update'
      params.expect(provider_type: [:name, :description])
    else
      params.expect(provider_types: [[:name, :description]])
    end
  end

  def set_provider_type
    if params[:action] == 'update'
      params[:provider_type] = params[:provider_type].merge(provider_id: params[:provider_id]) if params[:provider_id].present?
    else
      params[:provider_types] = params[:provider_types].map do |pt| pt.merge(provider_id: params[:provider_id]) end if params[:provider_id].present?
    end
  end
end
