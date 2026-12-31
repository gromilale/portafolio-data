
USE TransaccionesBancarias;

-- Consulta 1: Relación entre operaciones atípicas y fraude
select
	es_atipico,
	round(sum(amt),2) as 'monto total',
	ROUND(AVG(amt), 2) AS 'ticket promedio',
	COUNT(*) as 'total operaciones', 
	sum(is_fraud) as 'total fraudes', 
	round(sum(cast(is_fraud AS INT))*100.0/COUNT(*),2) as tasa_fraude_pct

	from transacciones_limpias
	group by es_atipico;

-- Consulta 2: Desempeño y riesgo de fraude por rubro y canal
select
	rubro_es,
	canal,
	round(sum(amt),2) as 'monto total',
	count(*) as 'total operaciones', 
	ROUND(AVG(amt), 2) AS 'ticket promedio',
	sum(is_fraud) as 'total fraudes', 
	round(sum(cast(is_fraud AS INT))*100.0/COUNT(*),2) as tasa_fraude_pct
	from transacciones_limpias
	group by rubro_es, canal
	order by tasa_fraude_pct desc;

-- Consulta 3: Rubros cuyo ticket promedio supera el ticket promedio global
select
	rubro_es,
	round(avg(amt),2) as ticket_promedio,
	round((select avg(amt) from transacciones_limpias),2) as promedio_global,
	round(round(avg(amt),2)-(select avg(amt) from transacciones_limpias),2) as diferencia_vs_global
	from transacciones_limpias
	group by rubro_es
	having (avg(amt)>(select avg(amt) from transacciones_limpias))
	order by ticket_promedio DESC;

-- Consulta 4:  Porcentaje total de atipicos y porcentaje total de fraudes
--				en cada franja horaria
with resumen_franja as(
	select
		franja_horaria,
		count(*) as total_operaciones,
		sum(cast(es_atipico AS int)) as total_atipicos,
		SUM(CAST(is_fraud AS INT)) as total_fraudes
	from transacciones_limpias
	group by franja_horaria
	)
select
	franja_horaria,
	total_atipicos * 100.0 / (SELECT SUM(total_atipicos) FROM resumen_franja) as pct_del_total_atipicos,
	total_fraudes * 100.0 / (SELECT SUM(total_fraudes) FROM resumen_franja) as pct_del_total_fraudes
	from resumen_franja
	order by pct_del_total_fraudes DESC;

-- Consulta 5: Top 3 comercios (merchant) que más dinero mueven dentro de cada rubro_es.
with ventas_comercio as(
	select
		rubro_es,
		merchant,
		round(sum(amt),2) as monto_total,
		count(*) as total_operaciones,
		rank() over (PARTITION BY rubro_es ORDER BY sum(amt) DESC) as ranking
		from transacciones_limpias
		group by rubro_es, merchant
)
select
	ranking,
	rubro_es,
	merchant,
	monto_total,
	total_operaciones
	from ventas_comercio
	where ranking <= 3
	order by rubro_es, ranking ASC;

-- Consulta 6: 5 transacciones individuales de mayor monto en cada año (2019 y 2020)
with montos_anio as(
	select
		anio,
		rubro_es,
		merchant,
		amt,
		trans_date_trans_time,
		is_fraud,
		row_number() over (partition by anio order by amt DESC) as ranking
		from transacciones_limpias
)
select
	anio,
	rubro_es,
	ranking,
	round(amt,2) as amt,
	merchant,
	trans_date_trans_time,
	is_fraud
	from montos_anio
	where ranking<=5
	order by anio, ranking;

-- Consulta 7: evolución mensual con acumulado y variación mes a mes
with tabla_aux as(
	select
		anio,
		mes,
		round(sum(amt),2) as total_mes
	from transacciones_limpias
	group by anio, mes
)
select
	anio, 
	mes,
	total_mes,
	sum(total_mes) over(partition by anio order by mes) as acumulado_anio,
	lag(total_mes) over(order by anio, mes) as mes_anterior,
	round((total_mes-lag(total_mes) over(order by anio, mes))*100.0/lag(total_mes) over(order by anio, mes),2) as variacion,
	CASE
		when lag(total_mes) over(order by anio, mes) IS NULL THEN '-'
		when total_mes > lag(total_mes) over(order by anio, mes) THEN '>'
		when total_mes < lag(total_mes) over(order by anio, mes) THEN '<'
	END as diferencia_act_vs_ant
from tabla_aux
order by anio, mes;

--Consulta 8: 
with estados as(
	select
		[state],
		count(*) as total_operaciones,
		round(sum(amt),2) as monto_total
	from transacciones_limpias
	group by [state]
)
select
    row_number() over(order by monto_total DESC) as ranking,
	[state],
	total_operaciones,
	monto_total,
	ROUND(monto_total * 100.0 / SUM(monto_total) OVER (), 2) AS pct_participacion,
	ROUND(SUM(monto_total) OVER (ORDER BY monto_total DESC) * 100.0
	/ SUM(monto_total) OVER (),2) AS pct_acumulado
from estados
order by ranking;


	





































