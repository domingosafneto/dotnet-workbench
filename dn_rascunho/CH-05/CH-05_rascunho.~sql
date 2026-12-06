-- Notas que podem ser canceladas
select n.prestador_id,
       n.numero,
       n.competencia,
decode(n.situacao,
       'N', 'Normal',
       'C', 'Cancelada',
       'S', 'Substituida',
       n.situacao) as situacao_nota,
       n.valor_iss,
       g.id as guia_id,
       g.valor_iss as valor_guia
from nfse n
     inner join guias g on g.prestador_id = n.prestador_id
                       and g.competencia = n.competencia
where n.situacao = 'N'
  and n.iss_retido = 'N'
  and n.valor_iss > 0
  and g.situacao = 'A'
  and sysdate < add_months(n.competencia, 1) + 10 -- prazo para cancelamento
order by n.prestador_id,
         n.numero;


-- guias         
select * from guias where rownum < 20 ;      
         

-- Nota 1 e da guia, prestador 25
select n.prestador_id,
       n.numero,
       n.competencia,
       n.situacao as situacao_nota,
       n.valor_iss as iss_nota,
       g.id as guia_id,
       g.situacao as situacao_guia,
       g.valor_iss as iss_guia
from nfse n
     inner join guias g on g.prestador_id = n.prestador_id
                       and g.competencia = n.competencia
where n.prestador_id = 25
  and n.numero = 1;       
  
  
-- ISS das notas que compõem a guia
select sum(round((n.valor_servicos - n.valor_deducoes)
                 * n.aliquota, 2)) as iss_calculado
from nfse n
where n.prestador_id = 25
  and n.competencia = date '2026-12-01'
  and n.situacao = 'N'
  and n.iss_retido = 'N';  
  
  
-- Confere o ISS das notas que compoem a guia
select sum(n.valor_iss) as total_iss
from nfse n
where n.prestador_id = 25
  and n.competencia = date '2026-12-01'
  and n.situacao = 'N'
  and n.iss_retido = 'N';  
  
  
-- Notas prestador 25, em Dez
select numero,
       situacao,
       valor_iss
from nfse
where prestador_id = 25
  and competencia = date '2026-12-01'
order by numero;  
  

  

 
  
