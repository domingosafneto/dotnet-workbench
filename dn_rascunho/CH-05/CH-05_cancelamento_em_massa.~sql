-- cancelamento em massa
update nfse
   set situacao = 'C',
       dt_cancelamento = sysdate,
       motivo_cancelamento = 'Teste CH-05 - Cancelamento em massa'
 where prestador_id = 25
   and competencia = date '2026-12-01'
   and numero in (4, 5)
   and situacao = 'N';
   
-- Notas 
select numero,
       situacao,
       valor_iss
from nfse
where prestador_id = 25
  and competencia = date '2026-12-01'
order by numero;   

-- valor guia
select id,
       situacao,
       valor_iss
from guias
where id = 97;
