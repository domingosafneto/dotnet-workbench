set define off
whenever sqlerror exit failure rollback

merge into guias g
using (
    select g.id,
           nvl(sum(n.valor_iss), 0) as valor_correto
    from guias g
        left join nfse n on n.prestador_id = g.prestador_id
                        and n.competencia = g.competencia
                        and n.situacao = 'N'
                        and n.iss_retido = 'N'
    where g.situacao = 'A'
    group by g.id,
             g.valor_iss
    having g.valor_iss <> nvl(sum(n.valor_iss), 0)
) s
on (g.id = s.id)
when matched then
    update set g.valor_iss = s.valor_correto,
               g.dt_atualizacao = sysdate
    where g.situacao = 'A'
      and g.valor_iss <> s.valor_correto;

commit;
exit