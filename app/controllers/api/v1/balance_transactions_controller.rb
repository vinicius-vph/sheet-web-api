class Api::V1::BalanceTransactionsController < ApplicationController
  before_action :check_balance_transaction, only: [:create, :update]

  def index
    @balance_transactions = BalanceTransaction.all
    render json: @balance_transactions
  end

  def create
    begin
      BalanceTransaction.create!(balance_transaction_params)
      render json: { message: I18n.t('flash.created', attribute: BalanceTransaction.model_name.human) }, status: :created
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def show
    @balance_transaction = BalanceTransaction.find_by_id(params[:id])
    return render json: { error: I18n.t('flash.not_found', attribute: BalanceTransaction.model_name.human) }, status: :not_found if @balance_transaction.nil?
    render json: @balance_transaction.as_json(only: [:category_id, :item, :value, :payment_date, :payment_scheduled_at, :provider_type_id, :observation, :state_id])
  end

  def update
    begin
      @balance_transaction = BalanceTransaction.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: BalanceTransaction.model_name.human) }, status: :not_found if @balance_transaction.nil?

      @balance_transaction.update!(balance_transaction_params)
      render json: { message: I18n.t('flash.updated', attribute: BalanceTransaction.model_name.human) }, status: :ok
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  def destroy
    begin
      @balance_transaction = BalanceTransaction.find_by_id(params[:id])
      return render json: { error: I18n.t('flash.not_found', attribute: BalanceTransaction.model_name.human) }, status: :not_found if @balance_transaction.nil?
      head :no_content
    rescue => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def balance_transaction_params
    if params[:action] == 'update'
      params.expect(balance_transaction: [:category_id, :item, :value, :payment_date, :payment_scheduled_at, :provider_type_id, :observation, :state_id])
    else
      params.expect(balance_transactions: [[:category_id, :item, :value, :payment_date, :payment_scheduled_at, :provider_type_id, :observation, :state_id]])
    end
  end

  def check_balance_transaction
    if params[:action] == 'update'
      invalid_params = true if params[:balance_transaction].blank? ||
                              (
                                params[:balance_transaction][:item].blank? ||
                                params[:balance_transaction][:value].blank? ||
                                params[:balance_transaction][:category_id].blank? ||
                                params[:balance_transaction][:provider_type_id].blank? ||
                                params[:balance_transaction][:state_id].blank?
                              )


      invalid_params = Category.find_by_id(params[:balance_transaction][:category_id]).nil? ||
                       ProviderType.find_by_id(params[:balance_transaction][:provider_type_id]).nil? ||
                       State.find_by_id(params[:balance_transaction][:state_id]).nil?
    else
      invalid_params = params[:balance_transactions].blank? ||
                       params[:balance_transactions].map { |bt|
                         bt[:item].blank? ||
                         bt[:value].blank? ||
                         bt[:category_id].blank? ||
                         bt[:provider_type_id].blank? ||
                         bt[:state_id].blank?
                       }.all?(true)

       invalid_params = params[:balance_transactions].map { |bt| Category.find_by_id(bt[:category_id]).present? || ProviderType.find_by_id(bt[:provider_type_id]).present? || State.find_by_id(bt[:state_id]).present? }.any?(nil?)
    end

    return render json: { error: 'Invalid Params For Balance Transaction' }, status: :unprocessable_entity if invalid_params
  end
end
