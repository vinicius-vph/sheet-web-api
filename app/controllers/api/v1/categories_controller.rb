class Api::V1::CategoriesController < ApplicationController
  before_action :check_resources, only: [:create]

  def index
    @categories = Category.all
    render json: @categories
  end

  def create
    begin
      Category.create!(category_params)
      render json: { message: I18n.t('flash.created', attribute: Category.model_name.human) }, status: :created
    rescue => e
      render json: e.record.errors, status: :unprocessable_entity
    end
  end

  def show
    @category = Category.find_by_id(params[:id])
    return render json: { error: I18n.t('flash.not_found', attribute: Category.model_name.human) }, status: :not_found if @category.nil?
    render json: @category.as_json(only: [:name, :description, :transaction_type])
  end

  def update
    begin
      @category = Category.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: Category.model_name.human) }, status: :not_found if @category.nil?

      @category.update!(category_params)
      render json: { message: I18n.t('flash.updated', attribute: Category.model_name.human) }, status: :ok
    rescue => e
      render json: e.record.errors, status: :unprocessable_entity
    end
  end

  def destroy
    begin
      @category = Category.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: Category.model_name.human) }, status: :not_found if @category.nil?
      return render json: { error: I18n.t('flash.not_deleted', attribute: Category.model_name.human) }, status: :unprocessable_entity unless removable_category?
      @category.destroy
      head :no_content
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def category_params
    return params.expect(categories: [[:name, :description, :transaction_type]]) if params[:action] == 'create'
    return params.expect(category: [:name, :description]) if params[:action] == 'update'
  end

  def check_resources
    render json: {"transaction_type": ["Invalid transaction type value"]}, status: :unprocessable_entity and return if params[:categories].map { |c| c[:transaction_type].blank? }.any?
  end

  def removable_category?
    return false if @category.nil? || @category.try(:name).nil?
    @category.balance_transactions.empty?
  end
end