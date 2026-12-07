-- restrições lógicas unique e primary key (unicidade)
select c.table_name,
       c.constraint_name,
       c.constraint_type,
       cc.column_name,
       cc.position
from user_constraints c inner join user_cons_columns cc
                      on cc.constraint_name = c.constraint_name
where c.table_name in ('NFSE', 'RPS', 'LOTES')
  and c.constraint_type in ('P', 'U') -- ok, unique
order by c.table_name,
         c.constraint_name,
         cc.position;
         
         
-- Indices únicos "físicos" 
select i.table_name,
       i.index_name,
       i.uniqueness,
       ic.column_name,
       ic.column_position
from user_indexes i inner join user_ind_columns ic
                            on ic.index_name = i.index_name
where i.table_name in ('NFSE', 'RPS')
  and i.uniqueness = 'UNIQUE'
order by i.table_name,
         i.index_name,
         ic.column_position;         


-- rps
select * from rps ;
         
         
-- notas iguais no mesmo rps
select n.rps_id,
       count(*) as quantidade
from nfse n
where n.rps_id is not null
group by n.rps_id
having count(*) > 1
order by quantidade desc;       


-- Estrutura da tabela RPS
select column_name,
       data_type,
       nullable
from user_tab_columns
where table_name = 'RPS'
order by column_id;  


-- Duplicidade de RPS ?
select r.prestador_id,
       r.numero,
       r.serie,
       r.tipo,
       count(*) as quantidade
from rps r
group by r.prestador_id,
         r.numero,
         r.serie,
         r.tipo
having count(*) > 1
order by quantidade desc;

         
