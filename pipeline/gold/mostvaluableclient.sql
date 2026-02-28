CREATE OR REFRESH MATERIALIZED VIEW gold.mostvaluableclient AS

WITH customer_metrics AS (
  SELECT
    customer_sk,
    COUNT(*) AS total_transacoes,
    ROUND(SUM(gross_value), 2) AS valor_total,
    ROUND(AVG(gross_value), 2) AS ticket_medio,
    MIN(data_hora) AS primeira_transacao,
    MAX(data_hora) AS ultima_transacao,
    COUNT(
      CASE 
        WHEN data_hora >= current_timestamp() - INTERVAL 30 DAYS 
        THEN 1 
      END
    ) AS transacoes_ultimos_30_dias,
    ROUND(SUM(fee_revenue), 2) AS comissao_total
  FROM lakehouse.silver.fact_transaction_revenue
  GROUP BY customer_sk
)

SELECT
  customer_sk,
  total_transacoes,
  valor_total,
  ticket_medio,
  primeira_transacao,
  ultima_transacao,
  transacoes_ultimos_30_dias,
  comissao_total,
  RANK() OVER (ORDER BY total_transacoes DESC) AS ranking_por_transacoes,
  current_timestamp() AS calculated_at
FROM customer_metrics;