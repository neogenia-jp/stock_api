# 指定期間の月間相場情報を、新しい月から順に1ヶ月ずつロードする
class QuotationRangeLoader
  # JPX への連続アクセスを避けるための待ち時間（秒）
  INTERVAL_SEC = 3

  # @param from [Date] 期間の開始月（日付部分は1日とすること）
  # @param to [Date] 期間の終了月（日付部分は1日とすること）
  # @param load_task [Rake::Task] 1ヶ月分をロードするタスク
  def initialize(from, to, load_task)
    @from = from
    @to = to
    @load_task = load_task
  end

  # 未取込の月をロードする。失敗した月があっても残りの月は続行する
  # @return [Array<String>] 取り込めなかった年月(yyyymm)
  def run
    _months.reject { |month| _loaded?(month) }.reject { |month| _load(month) }.map { |month| month.strftime('%Y%m') }
  end

  private

  def _months
    months = []
    month = @to
    while month >= @from
      months << month
      month = month.prev_month
    end
    months
  end

  def _loaded?(month)
    StockQuotation.where(m: month).exists?
  end

  # @return [Boolean] 取り込めたら true
  def _load(month)
    @load_task.reenable
    @load_task.invoke month.strftime('%Y%m')
    # 解析結果が0件でもロードタスクは正常終了するので、DB を見て判定する
    _loaded?(month)
  rescue StandardError => e
    Rails.logger.error "failed to load #{month.strftime('%Y%m')}: #{e.class}: #{e.message}"
    false
  ensure
    sleep INTERVAL_SEC
  end
end
