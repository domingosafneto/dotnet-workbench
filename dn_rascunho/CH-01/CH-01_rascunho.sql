-- contribuinte
select * 
from contribuintes 
where inscricao_municipal = '10000001' ;

-- notas fiscais 
select * 
from nfse 
where competencia = date '2026-09-01'
  and prestador_id = 1 -- 1, 13, 2
order by numero;

-- notas válidas
select numero,
       valor_servicos,
       valor_deducoes,
       base_calculo,
       aliquota,
       valor_iss,
       iss_retido,
       situacao
from nfse
where competencia = date '2026-09-01'
  and prestador_id = 1
order by iss_retido,
         numero;

-- comparação
select numero,
       valor_servicos,
       valor_deducoes,
       base_calculo,
       aliquota,
       base_calculo * aliquota as iss_bruto,
       valor_iss as iss_armazenado,
       round(base_calculo * aliquota, 2) as iss_round,
       round_ties_to_even(base_calculo * aliquota, 2) as round_bancario,
       valor_iss -  round_ties_to_even(base_calculo * aliquota, 2) AS diferenc
from nfse
WHERE competencia = date '2026-09-01'
  and prestador_id = 1
  and iss_retido = 'N'
  and situacao = 'N'
order by numero;

-- guia
select *
from guias
where prestador_id = 1
  and competencia = date '2026-09-01';
  
-- comprovação da divergência entre guia e notas
select g.prestador_id,
       g.competencia,
       g.valor_iss as valor_guia,
       sum(n.valor_iss) as valor_notas,
       g.valor_iss - sum(n.valor_iss) as diferenca
from guias g 
     join nfse n on n.prestador_id = g.prestador_id
                and n.competencia = g.competencia
where g.prestador_id = 1
  and g.competencia = date '2026-09-01'
  and n.situacao = 'N'
  and n.iss_retido = 'N'
group by g.prestador_id,
         g.competencia,
         g.valor_iss;  
  

-- 2026 guias do contribuinte 1
select g.prestador_id,
       g.competencia,
       g.valor_iss as valor_guia,
       nvl(sum(n.valor_iss), 0) as valor_notas,
       g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca
from guias g left join 
     nfse n on n.prestador_id = g.prestador_id
      and n.competencia = g.competencia
      and n.situacao = 'N'
      and n.iss_retido = 'N'
where g.prestador_id = 1
  and g.competencia >= date '2026-01-01'
  and g.competencia < date '2027-01-01'
group by g.prestador_id,
         g.competencia,
         g.valor_iss
order by g.competencia;


-- teste individual de prestador
select numero,
       valor_iss as iss_armazenado,
       round((valor_servicos - valor_deducoes) * aliquota, 2) as iss_recalculado,
       round((valor_servicos - valor_deducoes) * aliquota, 2) - valor_iss as diferenca
from nfse
where prestador_id = 13
  and competencia >= date '2026-01-01'
  and competencia < date '2027-01-01'
  and situacao = 'N'
  and iss_retido = 'N'
  and valor_iss <> round((valor_servicos - valor_deducoes) * aliquota, 2)
order by numero;


-- guias divergentes  2026
select g.prestador_id,
       g.competencia,
       g.situacao,
       g.valor_iss as valor_guia,
       nvl(sum(n.valor_iss), 0) as valor_notas,
       g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca
from guias g 
    left join nfse n on n.prestador_id = g.prestador_id
                    and n.competencia = g.competencia
                    and n.situacao = 'N'
                    and n.iss_retido = 'N'
where g.competencia >= date '2026-01-01'
  and g.competencia < date '2027-01-01'
group by g.prestador_id,
         g.competencia,
         g.situacao,
         g.valor_iss
having g.valor_iss <> nvl(sum(n.valor_iss), 0) -- soma da guia x soma do valor das notas
order by g.competencia,
         g.prestador_id;


-- divergencias
with divergencias as (
    select g.prestador_id,
           g.competencia,
           g.situacao,
           g.valor_iss as valor_guia,
           nvl(sum(n.valor_iss), 0) as valor_notas,
           g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca
    from guias g
        left join nfse n on n.prestador_id = g.prestador_id
                        and n.competencia = g.competencia
                        and n.situacao = 'N'
                        and n.iss_retido = 'N'
    where g.competencia >= date '2026-01-01'
      and g.competencia < date '2027-01-01'
    group by g.prestador_id,
             g.competencia,
             g.situacao,
             g.valor_iss
    having g.valor_iss <> nvl(sum(n.valor_iss), 0) -- soma da guia x soma do valor das notas
)
select count(*) as quantidade_guias,
       count(distinct prestador_id) as quantidade_contribuintes,
       min(competencia) as primeira_competencia,
       max(competencia) as ultima_competencia,
       sum(valor_guia) as total_guias,
       sum(valor_notas) as total_notas,
       sum(diferenca) as impacto_liquido,
       sum(case when diferenca > 0 then diferenca else 0 end) as valor_a_maior,
       sum(case when diferenca < 0 then abs(diferenca) else 0 end) as valor_a_menor
from divergencias;
         

-- impacto guia divergentes
with divergencias as (
    select g.prestador_id,
           g.competencia,
           g.situacao,
           g.valor_iss as valor_guia,
           nvl(sum(n.valor_iss), 0) as valor_notas,
           nvl(sum(round((n.valor_servicos - n.valor_deducoes) * n.aliquota, 2)), 0) as valor_recalculado,
           g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca   
    from guias g
        left join nfse n on n.prestador_id = g.prestador_id
                        and n.competencia = g.competencia
                        and n.situacao = 'N'
                        and n.iss_retido = 'N'
    group by g.prestador_id,
             g.competencia,
             g.situacao,
             g.valor_iss
    having g.valor_iss <> nvl(sum(n.valor_iss), 0)
)
select situacao,
       count(*) as quantidade_guias,
       count(distinct prestador_id) as quantidade_contribuintes,
       min(competencia) as primeira_competencia,
       max(competencia) as ultima_competencia,
       sum(valor_guia) as total_guias,
       sum(valor_notas) as total_notas,
       sum(diferenca) as impacto_liquido,
       sum(case when diferenca > 0 then diferenca else 0 end) as valor_a_maior,
       sum(case when diferenca < 0 then abs(diferenca) else 0 end) as valor_a_menor,
       sum(case when valor_guia = valor_recalculado then 1 else 0 end) as guias_compativeis_recalculo
from divergencias
group by situacao
order by situacao;


 -- abrangencia historica da auditoria
select min(competencia) as primeira_competencia,
       max(competencia) as ultima_competencia,
       count(*) as quantidade_guias,
       sum(case when competencia < date '2026-01-01' then 1 else 0 end) as guias_anteriores_2026
from guias; 


-- guias abertas antes da correcao
select g.id,
       g.prestador_id,
       g.competencia,
       g.situacao,
       g.dt_atualizacao,
       g.valor_iss as valor_guia,
       nvl(sum(n.valor_iss), 0) as valor_correto,
       g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca
from guias g
    left join nfse n on n.prestador_id = g.prestador_id
                    and n.competencia = g.competencia
                    and n.situacao = 'N'
                    and n.iss_retido = 'N'
where g.situacao = 'A'
group by g.id,
         g.prestador_id,
         g.competencia,
         g.situacao,
         g.dt_atualizacao,
         g.valor_iss
having g.valor_iss <> nvl(sum(n.valor_iss), 0)
order by g.competencia,
         g.prestador_id;
         
-- Dados antes/depois da correção (migration V002__ch01_corrige_guias_divergentes)
select *
from guias
where id in (3, 8, 50)
order by competencia,
         prestador_id;       
         
         
-- comprovacao que nao há mais nenhum registro divergente
select g.prestador_id,
       g.competencia,
       g.situacao,
       g.valor_iss as valor_guia,
       nvl(sum(n.valor_iss), 0) as valor_notas,
       g.valor_iss - nvl(sum(n.valor_iss), 0) as diferenca
from guias g
    left join nfse n on n.prestador_id = g.prestador_id
                    and n.competencia = g.competencia
                    and n.situacao = 'N'
                    and n.iss_retido = 'N'
group by g.prestador_id,
         g.competencia,
         g.situacao,
         g.valor_iss
having g.valor_iss <> nvl(sum(n.valor_iss), 0)
order by g.competencia,
         g.prestador_id;           




