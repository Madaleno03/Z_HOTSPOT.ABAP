*&---------------------------------------------------------------------*
*& Report Z_VALIDADENOME
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Z_VALIDADENOME.

* DECLARANDO TABELA QUE IREI USAR
TABLES: USR02.

* CRIANDO TYPES
TYPES: BEGIN OF TY_USER,
  BNAME TYPE USR02-BNAME,
  GLTGB TYPE USR02-GLTGB,
  UFLAG TYPE USR02-UFLAG,
  END OF TY_USER.

* CRIANDO TABELA INTERNA
DATA: T_USER     TYPE TABLE OF TY_USER,
      T_FIELDCAT TYPE SLIS_T_FIELDCAT_ALV,
      T_HEADER   TYPE SLIS_T_LISTHEADER.

* CRIANDO WORK AREA
DATA: W_USER     TYPE TY_USER,
      W_LAYOUT   TYPE SLIS_LAYOUT_ALV,
      W_FIELDCAT TYPE SLIS_FIELDCAT_ALV,
      W_HEADER   TYPE SLIS_LISTHEADER.

* INICIANDO A SELECAO DE DADOS
START-OF-SELECTION.
SELECT BNAME, GLTGB, UFLAG
  FROM USR02
  INTO TABLE @T_USER.
  END-OF-SELECTION.

* CRIANDO PERFORM
  PERFORM F_LAYOUT.
  PERFORM F_FIELDCAT.
  PERFORM F_DISPLAY.

*&---------------------------------------------------------------------*
*& Form F_LAYOUT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_layout .

* DEFININDO O LAYOUT DO ALV
  W_LAYOUT-ZEBRA = 'X'.
  W_LAYOUT-COLWIDTH_OPTIMIZE = 'X'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_FIELDCAT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_fieldcat .

* CRIANDO FIELDCAT MANUALMENTE
  REFRESH T_FIELDCAT.

  CLEAR W_FIELDCAT.
  W_FIELDCAT-FIELDNAME = 'BNAME'.
  W_FIELDCAT-SELTEXT_M = 'NOME'.
  W_FIELDCAT-COL_POS   = 1.
  APPEND W_FIELDCAT TO T_FIELDCAT.

  CLEAR W_FIELDCAT.
  W_FIELDCAT-FIELDNAME = 'GLTGB'.
  W_FIELDCAT-SELTEXT_M = 'VALIDADE'.
  W_FIELDCAT-COL_POS   = 2.
  APPEND W_FIELDCAT TO T_FIELDCAT.

  CLEAR W_FIELDCAT.
  W_FIELDCAT-FIELDNAME = 'UFLAG'.
  W_FIELDCAT-SELTEXT_M = 'STATUS'.
  W_FIELDCAT-COL_POS   = 3.
  APPEND W_FIELDCAT TO T_FIELDCAT.

* ATIVANDO HOTSPOT NO CAMPO "NOME"
  LOOP AT T_FIELDCAT INTO W_FIELDCAT.
    IF W_FIELDCAT-FIELDNAME = 'BNAME'.
       W_FIELDCAT-HOTSPOT   = 'X'.
    MODIFY T_FIELDCAT FROM W_FIELDCAT.
    ENDIF.
    ENDLOOP.

ENDFORM.



*&---------------------------------------------------------------------*
*& Form F_HEADER
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_header .

  REFRESH T_HEADER.
* CRIANDO VARIAVEL LOCAL
  DATA: VL_DATA TYPE SY-DATUM,
        VL_HORA TYPE SY-UZEIT,
        VL_USER TYPE SY-UNAME.

* CHAMANDO AS VARIAVEIS DECLARADAS
  VL_DATA = SY-DATUM.
  VL_HORA = SY-UZEIT.
  VL_USER = SY-UNAME.

  WRITE: SY-DATUM TO VL_DATA DD/MM/YYYY.
  WRITE: SY-UZEIT TO VL_HORA.
  WRITE: SY-UNAME TO VL_USER.

* PREENCHENDO CABECALHO
  CLEAR W_FIELDCAT.
  W_HEADER-TYP  = 'H'.
  W_HEADER-INFO = 'Relatório de Usuários com Hotspot e Popup.!'.
  APPEND W_HEADER TO T_HEADER.

  CLEAR W_FIELDCAT.
  W_HEADER-TYP  = 'S'.
  W_HEADER-INFO = VL_DATA.
  W_HEADER-KEY  = 'DATA: '.
  APPEND W_HEADER TO T_HEADER.

  CLEAR W_FIELDCAT.
  W_HEADER-TYP  = 'S'.
  W_HEADER-INFO = VL_HORA.
  W_HEADER-KEY  = 'HORA: '.
  APPEND W_HEADER TO T_HEADER.

  CLEAR W_FIELDCAT.
  W_HEADER-TYP  = 'S'.
  W_HEADER-INFO = VL_USER.
  W_HEADER-KEY  = 'USUARIO'.
  APPEND W_HEADER TO T_HEADER.

* USANDO A FUNCAO QUE EXIBE O CABECALHO
  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary       = T_HEADER
      I_LOGO                   = 'ENJOYSAP_LOGO'.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_DISPLAY
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_display .

* USANDO A FUNCAO QUE EXIBE O ALV
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
   EXPORTING
     I_CALLBACK_PROGRAM                = SY-REPID
     IS_LAYOUT                         = W_LAYOUT
     I_CALLBACK_TOP_OF_PAGE            = 'F_HEADER'
     I_CALLBACK_PF_STATUS_SET          = 'SET_PF_STATUS'
     I_CALLBACK_USER_COMMAND           = 'USER_COMMAND'
     IT_FIELDCAT                       = T_FIELDCAT
     I_DEFAULT                         = 'X'
     I_SAVE                            = 'X'
    TABLES
      t_outtab                          = T_USER.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.


ENDFORM.

 FORM HOTSPOT_CLICK USING E_FILEDNAME TYPE SLIS_FIELDNAME
                         E_SEL_TAB    TYPE SLIS_T_FIELDCAT_ALV
                         E_ROW_NO     TYPE SY-TABIX.

  READ TABLE T_USER INTO W_USER INDEX E_ROW_NO.
  IF SY-SUBRC = 0.
    MESSAGE |Você clicou no usuário: { w_user-bname }| TYPE 'I'.
  ENDIF.

ENDFORM.

FORM USER_COMMAND USING R_UCOMM LIKE SY-UCOMM
                        RS_SELFIELD TYPE SLIS_SELFIELD.

  IF RS_SELFIELD-FIELDNAME = 'BNAME'.
    READ TABLE T_USER INTO W_USER INDEX RS_SELFIELD-TABINDEX.
    IF SY-SUBRC = 0.

       CALL FUNCTION 'POPUP_TO_DISPLAY_TEXT'
        EXPORTING
          TEXTLINE1 = |Usuário clicado: { W_USER-BNAME }|
          TEXTLINE2 = |Status: { W_USER-UFLAG }|
          TITEL     = 'Detalhes do Usuário'.
    ENDIF.
  ENDIF.

ENDFORM.

FORM SET_PF_STATUS USING RT_EXTAB TYPE SLIS_T_EXTAB.
  SET PF-STATUS 'STANDARD'.
ENDFORM.