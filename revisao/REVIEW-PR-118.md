# Revisão do PR-118

**Revisor:** Domingos Neto (@domingos.sustentacao)  
**Branch:** `fix/lotes-ora-00001` → `main`  
**Chamado:** CH-01

## CH-01 — Arredondamento do ISS

**Solicitar alteração — `CalculoIss.vb`**

A mudança para `MidpointRounding.AwayFromZero` aproxima o arredondamento do .NET ao do Oracle, mas não resolve o chamado. Além disso, permanece a conversão desnecessária de `Decimal` para `Double`, que pode gerar imprecisões no cálculo.

Durante a investigação, identifiquei que o problema está na `PKG_GUIA.recalcular_guia`, que recalcula o ISS em vez de utilizar os valores já gravados nas notas.

Sugiro retirar esse ajuste do PR e tratar a questão do tipo `Decimal` e do arredondamento em outro chamado, após validar a regra fiscal.

A correção deve ser feita na geração da guia, sem alterar o comportamento atual da emissão de notas fiscais.