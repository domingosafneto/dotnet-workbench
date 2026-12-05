using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using NotaCarioca.Dados;
using Oracle.ManagedDataAccess.Client;

namespace NotaCarioca.Testes
{
    [TestClass]
    public class GuiaIntegracaoTests
    {
        [TestMethod]
        [TestCategory("Integracao")]
        public void Guia_DeveSomarIssArmazenadoNasNotas()
        {
            long prestadorId = 1;
            DateTime competencia = new DateTime(2026, 9, 1);

            using (var conn = OracleHelper.AbrirConexao())
            using (var tx = conn.BeginTransaction())
            {
                try
                {
                    decimal valorEsperado = Convert.ToDecimal(
                        OracleHelper.ExecuteScalar(conn, tx,
                            @"select nvl(sum(valor_iss), 0)
                              from nfse
                              where prestador_id = :prestador_id
                                and competencia = :competencia
                                and situacao = 'N'
                                and iss_retido = 'N'",
                            OracleHelper.P("prestador_id", OracleDbType.Int64, prestadorId),
                            OracleHelper.P("competencia", OracleDbType.Date, competencia)));

                    using (var cmd = OracleHelper.CriarProcedure(
                        conn, tx, "PKG_GUIA.RECALCULAR_GUIA"))
                    {
                        cmd.Parameters.Add(
                            OracleHelper.P("p_prestador_id", OracleDbType.Int64, prestadorId));

                        cmd.Parameters.Add(
                            OracleHelper.P("p_competencia", OracleDbType.Date, competencia));

                        cmd.ExecuteNonQuery();
                    }

                    decimal valorGuia = Convert.ToDecimal(
                        OracleHelper.ExecuteScalar(conn, tx,
                            @"select valor_iss
                              from guias
                              where prestador_id = :prestador_id
                                and competencia = :competencia",
                            OracleHelper.P("prestador_id", OracleDbType.Int64, prestadorId),
                            OracleHelper.P("competencia", OracleDbType.Date, competencia)));

                    Assert.AreEqual(valorEsperado, valorGuia);
                }
                finally
                {
                    tx.Rollback();
                }
            }
        }
    }
}
