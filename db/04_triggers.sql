SET DEFINE OFF
WHENEVER SQLERROR EXIT FAILURE

-- 2019: recalcula guia em cancelamentos (inclusive cancelamento administrativo em massa)
CREATE OR REPLACE TRIGGER TRG_NFSE_SITUACAO_GUIA
FOR UPDATE OF SITUACAO ON NFSE
COMPOUND TRIGGER

    TYPE t_guia IS RECORD (
        PRESTADOR_ID NFSE.PRESTADOR_ID%TYPE,
        COMPETENCIA  NFSE.COMPETENCIA%TYPE
    );

    TYPE t_guias IS TABLE OF t_guia
        INDEX BY VARCHAR2(100);

    v_guias t_guias;

    AFTER EACH ROW IS
        v_chave VARCHAR2(100);
    BEGIN
        IF :OLD.SITUACAO <> :NEW.SITUACAO THEN
            v_chave := :NEW.PRESTADOR_ID || '_' ||
                       TO_CHAR(:NEW.COMPETENCIA, 'YYYYMMDD');

            v_guias(v_chave).PRESTADOR_ID := :NEW.PRESTADOR_ID;
            v_guias(v_chave).COMPETENCIA := :NEW.COMPETENCIA;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_chave VARCHAR2(100);
    BEGIN
        v_chave := v_guias.FIRST;

        WHILE v_chave IS NOT NULL LOOP
            PKG_GUIA.recalcular_guia(
                v_guias(v_chave).PRESTADOR_ID,
                v_guias(v_chave).COMPETENCIA
            );

            v_chave := v_guias.NEXT(v_chave);
        END LOOP;
    END AFTER STATEMENT;

END TRG_NFSE_SITUACAO_GUIA;
/

SHOW ERRORS
EXIT