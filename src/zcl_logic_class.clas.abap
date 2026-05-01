CLASS zcl_logic_class DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS get_pdf_64
      IMPORTING
        VALUE(io_billingdoc) TYPE zchar10 RETURNING VALUE(pdf_64) TYPE string..


    TYPES : BEGIN OF ty_header,
              cin(250)     TYPE c,
              gstin(100)   TYPE c,
              pan(100)     TYPE c,
              cname(100)   TYPE c,
              caddr(250)   TYPE c,
              bname(100)   TYPE c,
              baddr(200)   TYPE c,
              bgstin(50)   TYPE c,
              bpan(50)     TYPE c,
              bscode(50)   TYPE c,
              sname(100)   TYPE c,
              saddr(200)   TYPE c,
              sgstin(50)   TYPE c,
              span(50)     TYPE c,
              ssupply(100) TYPE c,
              sscode(50)   TYPE c,
              debno(50)    TYPE c,
              date(50)     TYPE c,
              invno(50)    TYPE c,
              invdate(50)  TYPE c,
              eway(200)    TYPE c,
              psupply(100) TYPE c,
              qr(250)      TYPE c,
            END OF ty_header.

    TYPES : BEGIN OF ty_table,
              sr_no(4)     TYPE c,
              desc(100)    TYPE c,
              desc1(100)   TYPE c,
*              maktx2(100) TYPE c,
*              matnr2(50)  TYPE c,
              hsn(10)      TYPE c,
              reason(200)  TYPE c,
              qty(30)      TYPE c,
              rate(50)     TYPE c,
              total(20)    TYPE c,
              discount(20) TYPE c,
              taxcode(10)  TYPE c,
              tax(20)      TYPE c,
              cgst_r(10)   TYPE c,
              cgst(20)     TYPE c,
              sgst_r(10)   TYPE c,
              sgst(20)     TYPE c,
              igst_r(10)   TYPE c,
              igst(20)     TYPE c,
            END OF ty_table.

    TYPES : BEGIN OF ty_table2,
*              sr_no(4)     TYPE c,
*              hsn(10)      TYPE c,
*              tax(30)      TYPE c,
*              cgst_r(10)   TYPE c,
*              cgst(20)     TYPE c,
*              sgst_r(10)   TYPE c,
*              sgst(20)     TYPE c,
*              igst_r(10)   TYPE c,
*              igst(20)     TYPE c,

              sr_no2(4)  TYPE c,
              hsn(10)    TYPE c,
              tax        TYPE p LENGTH 16 DECIMALS 2,
              cgst_r(10) TYPE c,
              cgst(20)   TYPE c,
              sgst_r(10) TYPE c,
              sgst(20)   TYPE c,
              igst_r(10) TYPE c,
              igst(20)   TYPE c,
*              cgst_r   TYPE p LENGTH 16 DECIMALS 2,
*              cgst     TYPE p LENGTH 16 DECIMALS 2,
*              sgst_r   TYPE p LENGTH 16 DECIMALS 2,
*              sgst     TYPE p LENGTH 16 DECIMALS 2,
*              igst_r   TYPE p LENGTH 16 DECIMALS 2,
*              igst     TYPE p LENGTH 16 DECIMALS 2,
            END OF ty_table2.


    DATA : it_item2 TYPE TABLE OF ty_table2,
           wa_item2 TYPE ty_table2.

    TYPES : BEGIN OF ty_footer,
              ttax(30)      TYPE c,
              tcgst(30)     TYPE c,
              tsgst(30)     TYPE c,
              tigst(30)     TYPE c,
              tvalue(50)    TYPE c,
              tot_val(50)   TYPE c,
              tot_tax(50)   TYPE c,
              twords(200)   TYPE c,
              taxwords(200) TYPE c,
              remarks(200)  TYPE c,
              cname2(50)    TYPE c,
              ttaxable(200) TYPE c,
              reason(250)   TYPE c,
              truck(50)     TYPE c,
              tqty(20)      TYPE c,
              tax_amt(50)   TYPE c,
            END OF ty_footer.

    DATA  : gs_header TYPE ty_header,
            gs_table  TYPE ty_table,
            gs_footer TYPE ty_footer.

    DATA : lv_item   TYPE string,
           lv_header TYPE string,
           lv_footer TYPE string,
           lv_xml    TYPE string.

    DATA : gt_exp_inv TYPE TABLE OF ztb_debit_note,
           gw_exp_inv TYPE ztb_debit_note.

    DATA : lv_city(20) TYPE c,
           lv_pin(10)  TYPE c,
           lv_sr       TYPE int4.

    TYPES: BEGIN OF str_d,
             num   TYPE i,
             word1 TYPE string,
             word2 TYPE string,
           END OF str_d.
    TYPES : BEGIN OF ty_value,
              num  TYPE i,
              word TYPE c LENGTH 20,
            END OF ty_value.
    DATA : lt_d TYPE TABLE OF    ty_value,
           ls_d TYPE  ty_value.

    DATA: ls_h TYPE str_d,
          ls_k TYPE str_d,
          ls_m TYPE str_d,
          ls_b TYPE str_d,
          ls_t TYPE str_d,
          ls_o TYPE str_d.

    DATA lv_int TYPE i.
    DATA lv_int1 TYPE i.
    DATA lv_int2 TYPE i.
    DATA lv_dec_s TYPE string.
    DATA lv_dec   TYPE i.
    DATA: lv_dec9  TYPE p DECIMALS 2,
          lv_dec5  TYPE p DECIMALS 5,
          lv_dmbtr TYPE dmbtr.
    DATA lv_wholenum TYPE i.
    DATA lv_inp1 TYPE string.
    DATA lv_inp2 TYPE string.
    DATA lv_dec_words TYPE c LENGTH 255.


    DATA : lv_nopkg TYPE i.
    DATA : iv_num   TYPE string,
           rv_words TYPE string,
           lv_comp  TYPE string,
           iv_level TYPE i.

    TYPES : BEGIN OF ty_pkg,
              salesdocument     TYPE i_billingdocumentitem-salesdocument,
              salesdocumentitem TYPE i_billingdocumentitem-salesdocumentitem,
              nopkg             TYPE i,
            END OF ty_pkg.

    DATA : it_pkg TYPE TABLE OF ty_pkg,
           wa_pkg TYPE ty_pkg.

    METHODS num2words IMPORTING iv_num          TYPE string OPTIONAL
                                lv_comp         TYPE string OPTIONAL
                      CHANGING  iv_level        TYPE i OPTIONAL
                      RETURNING VALUE(rv_words) TYPE string  .


    "Added by Siddharth for identical quantity sum
    DATA: lv_total_qty_check TYPE p DECIMALS 3,
          lv_first_uom       TYPE meins,
          lv_uom_identical   TYPE abap_bool VALUE abap_true,
          lv_normalized_uom  TYPE meins,
          lv_final_total_qty TYPE string,
          lv_msme type i_bupaidentification-BPIdentificationNumber.
    "ended here


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_LOGIC_CLASS IMPLEMENTATION.


  METHOD get_pdf_64.

    DATA template TYPE string.

    DATA: lv_roundoff_amount TYPE i_billingdocitemprcgelmntbasic-conditionamount,
          lv_state_cd(2)     TYPE c.


    SELECT SINGLE supplierinvoice,
                  postingdate,
                  fiscalyear,
                  supplierinvoiceidbyinvcgparty,
                  invoicingparty,
                  companycode,
                  documentdate      "Added by Siddharth 15/12/2025
             FROM c_supplierinvoicedex
            WHERE supplierinvoice = @io_billingdoc
            INTO  @DATA(wa_c_supplierinvoicedex).

    IF wa_c_supplierinvoicedex IS NOT INITIAL.

"Added by Siddharth 16/12/2025
 SELECT SINGLE bpidentificationnumber FROM i_bupaidentification
                    WHERE businesspartner = @wa_c_supplierinvoicedex-InvoicingParty
                    AND   bpidentificationtype = 'ZMSME'
                   INTO @DATA(wa_msme).
                   if sy-subrc = 0.
                   lv_msme = wa_msme.
                   endif.

 "ended here


 "Added by Siddharth 18/12/2025
  SELECT SINGLE supplierinvoice,
                fiscalyear,
                yy1_truckno2_mih,
                yy1_remarks_mih,
                yy1_reason_mih,
                InvoicingParty
           FROM i_supplierinvoiceapi01
          WHERE supplierinvoice = @io_billingdoc
            AND fiscalyear      = @wa_c_supplierinvoicedex-fiscalyear
           INTO @DATA(wa_custom_fields).

  IF wa_custom_fields IS NOT INITIAL.
    gs_footer-truck   = wa_custom_fields-yy1_truckno2_mih.
    gs_footer-remarks = wa_custom_fields-yy1_remarks_mih.
    gs_footer-reason  = wa_custom_fields-yy1_reason_mih.

    CONDENSE: gs_footer-truck,
              gs_footer-remarks,
              gs_footer-reason.
  ENDIF.
  "ended here

      SELECT SINGLE companycode,
                    companycodename,
                    country,
                    addressid
                    FROM i_companycode
                    WHERE companycode = @wa_c_supplierinvoicedex-companycode
                    INTO @DATA(wa_companycode).

      SELECT SINGLE * FROM i_address_2
       WITH PRIVILEGED ACCESS
       WHERE addressid = @wa_companycode-addressid
       INTO @DATA(wa_addr_c).

      SELECT SINGLE * FROM i_regiontext WHERE region = @wa_addr_c-region "country = @wa_companycode-country
      AND language = @sy-langu
     INTO @DATA(wa_region_c).

      SELECT SINGLE * FROM i_countrytext WHERE country = @wa_companycode-country
      AND language = @sy-langu
      INTO @DATA(wa_country_c).



      IF wa_companycode-companycode = '1000'.

        gs_header-cin = |CIN : 'U24121UP1978PTC004680'|.
        gs_header-gstin = '09AAACD8005H1ZU'.
        gs_header-pan = 'AAACD8005H'.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : { gs_header-gstin }|.
        gs_header-cin = |{ gs_header-cin }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-regionname } Code : { wa_region_c-region }|.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }PAN : { gs_header-pan }|.

        gs_header-caddr = |{ wa_addr_c-streetname } { wa_addr_c-streetsuffixname1 } { wa_addr_c-streetsuffixname2 } | .
        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }{ wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }|.

*        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : '09AAACD8005H1ZU'|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-RegionName } Code : { wa_region_c-Region }|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }CIN : 'U24121UP1978PTC004680'|.

      ELSEIF wa_companycode-companycode = '2000'.
        gs_header-cin = |CIN : 'U74899UP1988PTC123472'|.
        gs_header-gstin = '09AAACH5716K1ZF'.
        gs_header-pan = 'AAACH5716K'.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : { gs_header-gstin }|.
        gs_header-cin = |{ gs_header-cin }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-regionname } Code : { wa_region_c-region }|.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }PAN : { gs_header-pan }|.

        gs_header-caddr = |{ wa_addr_c-streetname } { wa_addr_c-streetsuffixname1 } { wa_addr_c-streetsuffixname2 } { wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }| .
        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }{ wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }|.
*        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : '09AAACH5716K1ZF'|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-RegionName } Code : { wa_region_c-Region }|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }CIN : 'U74899UP1988PTC123472'|.

      ELSEIF wa_companycode-companycode = '3000'.

        gs_header-cin = |CIN : 'U24233UP2015PTC069091'|.
        gs_header-gstin = '09AAFCD2604R2ZA'.
        gs_header-pan = 'AAFCD2604R'.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : { gs_header-gstin }|.
        gs_header-cin = |{ gs_header-cin }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-regionname } Code : { wa_region_c-region }|.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }PAN : { gs_header-pan }|.

        gs_header-caddr = |{ wa_addr_c-streetname } { wa_addr_c-streetsuffixname1 } { wa_addr_c-streetsuffixname2 } { wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }| .
        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }{ wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }|.
*        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : '09AAFCD2604R2ZA'|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-RegionName } Code : { wa_region_c-Region }|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }CIN : 'U24233UP2015PTC069091'|.

      ELSEIF wa_companycode-companycode = '4000'.

        gs_header-cin = |CIN : 'U51311UP1998PTC123473'|.
        gs_header-gstin = '09AABCD2003N1ZU'.
        gs_header-pan = 'AABCD2003N'.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : { gs_header-gstin }|.
        gs_header-cin = |{ gs_header-cin }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-regionname } Code : { wa_region_c-region }|.
        gs_header-cin = |{ gs_header-cin }.{ cl_abap_char_utilities=>newline }PAN : { gs_header-pan }|.

        gs_header-caddr = |{ wa_addr_c-streetname } { wa_addr_c-streetsuffixname1 } { wa_addr_c-streetsuffixname2 } { wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }| .
        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }{ wa_addr_c-cityname }-{ wa_addr_c-postalcode } { wa_region_c-regionname }|.
*        gs_header-caddr = |{ gs_header-caddr }.{ cl_abap_char_utilities=>newline }GSTIN/UIN : '09AABCD2003N1ZU'|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }State Name : { wa_region_c-RegionName } Code : { wa_region_c-Region }|.
*        gs_header-caddr = |{ gs_header-caddr }{ cl_abap_char_utilities=>newline }CIN : 'U51311UP1998PTC123473'|.

      ENDIF.

      gs_header-cname  = wa_companycode-companycodename.
      gs_header-cname  = to_upper( gs_header-cname ).
      gs_footer-cname2 = wa_companycode-companycodename.
      gs_footer-cname2 = to_upper( gs_footer-cname2 ).



 "added by Siddharth 06-01-26 for manual address entered
data : lv_suppl_name type string,
       lv_suppl_tax type string,
       lv_suppl_pan type string.
SELECT SINGLE  businesspartner,
                     personnumber,
                     independentaddressid,
                     businesspartnerfullname
                     FROM  i_businesspartner
                     WHERE businesspartner = @wa_c_supplierinvoicedex-invoicingparty
                       INTO @DATA(wa_businesspartner).
      IF wa_businesspartner IS NOT INITIAL.
        SELECT SINGLE supplier, addressid, suppliername, taxnumber3, country, region, bpsupplierfullname,
                      businesspartnerpannumber
         FROM i_supplier
          WHERE supplier = @wa_businesspartner-businesspartner
          INTO @DATA(wa_supplier).

        SELECT SINGLE * FROM i_address_2
         WITH PRIVILEGED ACCESS
         WHERE addressid = @wa_supplier-addressid
         INTO @data(wa_addr2).

        SELECT SINGLE * FROM i_regiontext WHERE country = @wa_addr2-country
        AND region = @wa_addr2-region
        AND language = @sy-langu
       INTO @DATA(wa_region).

        SELECT SINGLE * FROM i_countrytext WHERE country = @wa_addr2-country
        AND language = @sy-langu
        INTO @DATA(wa_country).
endif.

      select single *
      from C_SUPPLIERINVOICEITEMDEX
      where supplierinvoice = @wa_c_supplierinvoicedex-supplierinvoice
      into @data(wa_c_invoiceitem).

      select single * from i_purchaseorderitemapi01
      where purchaseorder = @wa_c_invoiceitem-PurchaseOrder
      and PurchaseOrderItem = @wa_c_invoiceitem-PurchaseOrderItem
      into @data(wa_poitem).

if wa_poitem-Subcontractor is not initial and wa_poitem-ManualDeliveryAddressID is initial.
      select single * from i_supplier
      where supplier = @wa_poitem-Subcontractor
      into @data(wa_bill_suppl).

      select single BPidentificationnumber
          from i_bupaidentification
          where businesspartner = @wa_poitem-Subcontractor
          into @data(wa_pan1).

lv_suppl_name = wa_bill_suppl-SupplierName.
lv_suppl_tax = wa_bill_suppl-TaxNumber3.
lv_suppl_pan = wa_pan1.

      select single * from i_address_2
      with privILEGED ACCESS
      where addressid = @wa_bill_suppl-AddressID
      into @data(wa_suppl_addr).

    elseif wa_poitem-ManualDeliveryAddressID is not initial and wa_poitem-Subcontractor is initial.
     select single * from i_address_2
      with privILEGED ACCESS
      where addressid = @wa_poitem-ManualDeliveryAddressID
      into @wa_suppl_addr.

lv_suppl_name = wa_suppl_addr-OrganizationName1.
lv_suppl_pan = wa_suppl_addr-AddressSearchTerm2.
lv_suppl_tax = wa_suppl_addr-AddressSearchTerm1.

elseif wa_poitem-ManualDeliveryAddressID is initial and wa_poitem-Subcontractor is initial.
      SELECT SINGLE  businesspartner,
                     personnumber,
                     independentaddressid,
                     businesspartnerfullname
                     FROM  i_businesspartner
                     WHERE businesspartner = @wa_c_supplierinvoicedex-invoicingparty
                       INTO @DATA(wa_businesspartner_suppl).
      IF wa_businesspartner IS NOT INITIAL.
        SELECT SINGLE supplier, addressid, suppliername, taxnumber3, country, region, bpsupplierfullname,
                      businesspartnerpannumber
         FROM i_supplier
          WHERE supplier = @wa_businesspartner-businesspartner
          INTO @DATA(wa_supplier_bill).


          select single BPidentificationnumber
          from i_bupaidentification
          where businesspartner = @wa_businesspartner-businesspartner
          into @data(wa_pan).


        SELECT SINGLE * FROM i_address_2
         WITH PRIVILEGED ACCESS
         WHERE addressid = @wa_supplier-addressid
         INTO @wa_suppl_addr.

         lv_suppl_name = wa_businesspartner_suppl-BusinessPartner.
         lv_suppl_tax = wa_supplier_bill-TaxNumber3.
lv_suppl_pan = wa_pan.
endif.
 ENDIF.
        SELECT SINGLE * FROM i_regiontext WHERE country = @wa_suppl_addr-country
        AND region = @wa_suppl_addr-region
        AND language = @sy-langu
       INTO @DATA(wa_region_bill).

        SELECT SINGLE * FROM i_countrytext WHERE country = @wa_suppl_addr-country
        AND language = @sy-langu
        INTO @DATA(wa_country_bill).


*
* "added by Siddharth 06-01-26 for manaul address entered
*
*      select single *
*      from C_SUPPLIERINVOICEITEMDEX
*      where supplierinvoice = @wa_c_supplierinvoicedex-supplierinvoice
*      into @data(wa_c_invoiceitem).
*
*      select single * from i_purchaseorderitemapi01
*      where purchaseorder = @wa_c_invoiceitem-PurchaseOrder
*      and PurchaseOrderItem = @wa_c_invoiceitem-PurchaseOrderItem
*      into @data(wa_poitem).
*
*if wa_poitem-Subcontractor is not initial.
*      select single * from i_supplier
*      where supplier = @wa_poitem-Subcontractor
*      into @data(wa_bill_suppl).
*
*      select single * from i_address_2
*      with privILEGED ACCESS
*      where addressid = @wa_bill_suppl-AddressID
*      into @data(wa_suppl_addr).
*
*    elseif wa_poitem-ManualDeliveryAddressID is not initial.
*     select single * from i_address_2
*      with privILEGED ACCESS
*      where addressid = @wa_poitem-ManualDeliveryAddressID
*      into @wa_suppl_addr.
*    endif.
*
**      "ended here

      SELECT supplierinvoice,
             fiscalyear,
             supplierinvoiceitem,
             purchaseorderitemmaterial,
             plant,
             purchaseorder,
             purchaseorderitem,
             qtyinpurchaseorderpriceunit,
             purchaseorderpriceunit,
             purchaseorderquantityunit,
             prmthbreferencedocument,
             prmthbreferencedocumentfsclyr,
             prmthbreferencedocumentitem
             FROM c_supplierinvoiceitemdex
             WHERE  supplierinvoice = @io_billingdoc
              AND   fiscalyear      = @wa_c_supplierinvoicedex-fiscalyear
             INTO TABLE @DATA(it_item).

      IF it_item IS NOT INITIAL.

        SELECT materialdocumentyear,
               materialdocument,
               materialdocumentitem,
               batch
               FROM i_materialdocumentitem_2
               FOR ALL ENTRIES IN @it_item
               WHERE materialdocumentyear       = @it_item-prmthbreferencedocumentfsclyr
                 AND materialdocument           = @it_item-prmthbreferencedocument
                 AND materialdocumentitem   = @it_item-prmthbreferencedocumentitem
                INTO TABLE @DATA(it_matdoc2).

      ENDIF.

      SELECT SINGLE  supplierinvoice,
                     fiscalyear,
                     taxcode,
                     supplierinvoicetaxcounter,
                     taxamount,
                     taxbaseamountintranscrcy,
                     taxamountincocodecrcy,
                     taxbaseamountincocodecrcy
                     FROM  i_supplierinvoicetaxapi01
                     WHERE  supplierinvoice = @io_billingdoc
                      AND   fiscalyear      = @wa_c_supplierinvoicedex-fiscalyear
                     INTO @DATA(ls_tax).



    ENDIF.

    IF it_item IS NOT INITIAL.
      SELECT product,
             language,
             productdescription
             FROM i_productdescription
             FOR ALL ENTRIES IN @it_item
             WHERE product = @it_item-purchaseorderitemmaterial
               AND language = 'E'
             INTO TABLE @DATA(it_prod_desc).
*_PRODUCTPLANTBASIC
      SELECT product,
             plant,
             consumptiontaxctrlcode
             FROM i_productplantbasic
             FOR ALL ENTRIES IN @it_item
             WHERE product = @it_item-purchaseorderitemmaterial
               AND plant   = @it_item-plant
             INTO TABLE @DATA(it_product_basic).
*C_PURCHASEORDERITEMDEX
      SELECT purchaseorder,
             purchaseorderitem,
             netpriceamount
             FROM c_purchaseorderitemdex
             FOR ALL ENTRIES IN @it_item
             WHERE purchaseorder = @it_item-purchaseorder
               AND purchaseorderitem = @it_item-purchaseorderitem
              INTO TABLE @DATA(it_purchaseorderitemdex).

    ENDIF.


    gs_header-debno = wa_c_supplierinvoicedex-supplierinvoice.
    gs_header-date  = |{ wa_c_supplierinvoicedex-postingdate+6(2) }.{ wa_c_supplierinvoicedex-postingdate+4(2) }.{ wa_c_supplierinvoicedex-postingdate+0(4) }.|.
    gs_header-invno = wa_c_supplierinvoicedex-supplierinvoiceidbyinvcgparty.
    gs_header-invdate = |{ wa_c_supplierinvoicedex-documentdate+6(2) }.{ wa_c_supplierinvoicedex-postingdate+4(2) }.{ wa_c_supplierinvoicedex-postingdate+0(4) }.|.
    gs_header-bname  = wa_businesspartner-businesspartnerfullname.
    gs_header-sname  = lv_suppl_name.

    gs_header-baddr = |{ wa_addr2-streetname } { wa_addr2-streetsuffixname1 } { wa_addr2-streetsuffixname2 } { wa_addr2-cityname }| .
    gs_header-baddr = |{ gs_header-baddr }.{ cl_abap_char_utilities=>newline }District : { wa_addr2-districtname }|.
    gs_header-baddr = |{ gs_header-baddr }{ cl_abap_char_utilities=>newline }Pin : { wa_addr2-postalcode }|.
    gs_header-baddr = |{ gs_header-baddr }{ cl_abap_char_utilities=>newline }{ wa_region-regionname },{ wa_country-countryname }|.

    gs_header-saddr = |{ wa_suppl_addr-streetname } { wa_suppl_addr-streetsuffixname1 } { wa_suppl_addr-streetsuffixname2 } { wa_suppl_addr-cityname }| .
    gs_header-saddr = |{ gs_header-saddr }.{ cl_abap_char_utilities=>newline }District : { wa_suppl_addr-districtname }|.
    gs_header-saddr = |{ gs_header-saddr }{ cl_abap_char_utilities=>newline }Pin : { wa_suppl_addr-postalcode }|.
    gs_header-saddr = |{ gs_header-saddr }{ cl_abap_char_utilities=>newline }{ wa_region_bill-regionname },{ wa_country_bill-countryname }|.

    gs_header-bgstin  = wa_supplier-taxnumber3.
    gs_header-bpan    = wa_supplier-businesspartnerpannumber.
    gs_header-psupply = wa_region-regionname.
    gs_header-bscode = wa_region-region.

    gs_header-sgstin  = lv_suppl_tax.
    gs_header-span    = lv_suppl_pan.
    gs_header-ssupply = wa_region_bill-regionname.
    gs_header-sscode = wa_region_bill-region.

    CONDENSE : gs_header-caddr,gs_header-cname,gs_header-gstin,gs_header-cin,gs_header-pan,
               gs_header-bpan,gs_header-bscode,gs_header-bgstin,gs_header-psupply,gs_header-baddr,
               gs_header-bname,gs_header-debno,gs_header-date,gs_header-invno,gs_header-invdate,
               gs_header-eway,gs_header-qr,gs_header-span,gs_header-saddr,gs_header-sname,gs_header-sscode,
               gs_header-sgstin,gs_header-ssupply.

    lv_header    =  |<form1>| &&
                    |    <Main>| &&
                    |        <Top>| &&
                    |            <Caddress>{ gs_header-caddr }</Caddress>| &&
                    |            <Cname>{ gs_header-cname }</Cname>| &&
*                    |            <Gstin>{ gs_header-gstin }</Gstin>| &&
                    |            <Cin>{ gs_header-cin }</Cin>| &&
                    |            <Msmeno>{ lv_msme  }</Msmeno>| &&
*                    |            <Pan>{ gs_header-pan }</Pan>| &&
                    |        </Top>| &&
                    |        <Details>| &&
                    |            <Billed>| &&
                    |                <Bpan>{ gs_header-bpan }</Bpan>| &&
                    |                <Bscode>{ gs_header-bscode }</Bscode>| &&
                    |                <Bgstin>{ gs_header-bgstin }</Bgstin>| &&
                    |                <Psupply>{ gs_header-psupply }</Psupply>| &&
                    |                <Baddress>{ gs_header-baddr }</Baddress>| &&
                    |                <Bname>{ gs_header-bname }</Bname>| &&
                    |            </Billed>| &&
                    |            <Debit>| &&
                    |                <Eway>{ gs_header-eway }</Eway>| &&
                    |                <Debitno>{ gs_header-debno }</Debitno>| &&
                    |                <Ddate>{ gs_header-date }</Ddate>| &&
                    |                <Invno>{ gs_header-invno }</Invno>| &&
                    |                <Invdate>{ gs_header-invdate }</Invdate>| &&
                    |            </Debit>| &&
                    |            <Ship>| &&
                    |                <Span>{ gs_header-span }</Span>| &&
                    |                <Sscode>{ gs_header-sscode }</Sscode>| &&
                    |                <Sgstin>{ gs_header-sgstin }</Sgstin>| &&
                    |                <Ssupply>{ gs_header-ssupply }</Ssupply>| &&
                    |                <Saddress>{ gs_header-saddr }</Saddress>| &&
                    |                <Sname>{ gs_header-sname }</Sname>| &&
                    |            </Ship>| &&
                    |        </Details>| &&
                    |        <Body>| &&
                    |            <Table>| &&
                    |                <Items>| &&
                    |                    <Header/>| ."&&


    CLEAR : lv_sr.

    LOOP AT it_item INTO DATA(wa_item).

      lv_sr = lv_sr + 1.

      gs_table-sr_no = lv_sr.
      gs_table-sr_no = |{ gs_table-sr_no ALPHA = OUT }|.

      TRY.
          gs_table-desc =
                         it_prod_desc[ product = wa_item-purchaseorderitemmaterial ]-productdescription.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.


*        gs_table-maktx = |{ gs_table-maktx }{ wa_item-b }|.

      TRY.
          gs_table-desc1 =
it_matdoc2[ materialdocumentyear = wa_item-prmthbreferencedocumentfsclyr materialdocument = wa_item-prmthbreferencedocument materialdocumentitem = wa_item-prmthbreferencedocumentitem ]-batch.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.

*        gs_table-maktx = |{ gs_table-maktx }.{ cl_abap_char_utilities=>newline } / { gs_table-batch }|.

      TRY.
          gs_table-hsn =
                         it_product_basic[ product = wa_item-purchaseorderitemmaterial plant = wa_item-plant ]-consumptiontaxctrlcode.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.

      IF wa_item-qtyinpurchaseorderpriceunit IS NOT INITIAL.
        CLEAR lv_dec9.
        lv_dec9 = wa_item-qtyinpurchaseorderpriceunit.
        gs_table-qty = lv_dec9.
      ENDIF.

      TRY.
          gs_table-rate =
                         it_purchaseorderitemdex[ purchaseorder = wa_item-purchaseorder purchaseorderitem = wa_item-purchaseorderitem ]-netpriceamount.
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.

      CLEAR lv_dec9.
      lv_dec9 = gs_table-rate.
      IF lv_dec9 IS NOT INITIAL.
        gs_table-total = gs_table-qty * lv_dec9.
*            gs_table-tax   = gs_table-qty * lv_dec9.
      ENDIF.
      CLEAR lv_dec9.

      IF ls_tax-taxcode = 'G1'.
        gs_table-cgst_r = '2.500'.
        gs_table-sgst_r = '2.500'.
        gs_table-cgst   = gs_table-total * '0.025'.
        gs_table-sgst   = gs_table-total * '0.025'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ELSEIF ls_tax-taxcode = 'G0'.
        gs_table-cgst_r = '0.000'.
        gs_table-sgst_r = '0.000'.
        gs_table-cgst   = gs_table-total * '0.000'.
        gs_table-sgst   = gs_table-total * '0.000'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ELSEIF ls_tax-taxcode = 'G2'.
        gs_table-cgst_r = '6.000'.
        gs_table-sgst_r = '6.000'.
        gs_table-cgst   = gs_table-total * '0.06'.
        gs_table-sgst   = gs_table-total * '0.06'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ELSEIF ls_tax-taxcode = 'G3'.
        gs_table-cgst_r = '9.000'.
        gs_table-sgst_r = '9.000'.
        gs_table-cgst   = gs_table-total * '0.09'.
        gs_table-sgst   = gs_table-total * '0.09'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ELSEIF ls_tax-taxcode = 'G4'.
        gs_table-cgst_r = '14.000%'.
        gs_table-sgst_r = '14.000%'.
        gs_table-cgst   = gs_table-total * '0.14'.
        gs_table-sgst   = gs_table-total * '0.14'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ELSEIF ls_tax-taxcode = 'G5'.
        gs_table-igst_r = '5.000%'.
        gs_table-igst   = gs_table-total * '0.05'.
        gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
      ELSEIF ls_tax-taxcode = 'G6'.
        gs_table-igst_r = '12.000%'.
        gs_table-igst   = gs_table-total * '0.12'.
        gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
      ELSEIF ls_tax-taxcode = 'G7'.
        gs_table-igst_r = '18.000%'.
        gs_table-igst   = gs_table-total * '0.18'.
        gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
      ELSEIF ls_tax-taxcode = 'G8'.
        gs_table-igst_r = '28.000%'.
        gs_table-igst   = gs_table-total * '0.28'.
        gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
      ELSEIF ls_tax-taxcode = 'GA'.
        gs_table-igst_r = '0.000%'.
        gs_table-igst   = gs_table-total * '0.00'.
        gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
      ELSEIF ls_tax-taxcode = 'GB'.
        gs_table-cgst_r = '0.000%'.
        gs_table-sgst_r = '0.000%'.
        gs_table-cgst   = gs_table-total * '0.000'.
        gs_table-sgst   = gs_table-total * '0.000'.
        gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
        gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
      ENDIF.

      IF  gs_table-total IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_table-total.
        gs_table-total = lv_dec9.
      ENDIF.

      gs_footer-tvalue = gs_footer-tvalue + gs_table-total.
      gs_footer-tot_val  = gs_footer-tot_val  + gs_table-total + gs_table-cgst + gs_table-sgst + gs_table-igst.
      gs_footer-tot_tax  = gs_footer-tot_tax  + gs_table-cgst + gs_table-sgst + gs_table-igst.

      IF  gs_table-rate IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_table-rate.
        gs_table-rate = lv_dec9.
      ENDIF.

*       IF  gs_table-cgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-cgst_r.
*         gs_table-cgst_r = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-sgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-sgst_r.
*         gs_table-sgst_r = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-igst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-igst_r.
*         gs_table-igst_r = lv_dec9.
*       ENDIF.

      IF  gs_table-cgst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_table-cgst.
        gs_table-cgst = lv_dec9.
      ENDIF.

      IF  gs_table-sgst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_table-sgst.
        gs_table-sgst = lv_dec9.
      ENDIF.

      IF  gs_table-igst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_table-igst.
        gs_table-igst = lv_dec9.
      ENDIF.

      IF  gs_table-tax IS NOT INITIAL.
        CLEAR : lv_dec9.
        CONDENSE gs_footer-ttaxable.
        lv_dec9 = gs_table-tax.
        gs_footer-ttaxable = gs_footer-ttaxable + lv_dec9.
      ENDIF.

      IF  gs_footer-tvalue IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_footer-tvalue.
        gs_footer-tvalue = lv_dec9.
      ENDIF.

      IF  gs_footer-tot_val IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_footer-tot_val.
        gs_footer-tot_val = lv_dec9.
      ENDIF.


      gs_footer-tax_amt = gs_footer-tax_amt + gs_table-cgst + gs_table-sgst + gs_table-igst.

      IF  gs_footer-tax_amt IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = gs_footer-tax_amt.
        gs_footer-tax_amt = lv_dec9.
      ENDIF.


      CONDENSE : gs_table-sr_no,gs_table-desc,gs_table-hsn,gs_table-reason,gs_table-qty,
                 gs_table-rate,gs_table-total,gs_table-discount,gs_table-tax,gs_table-cgst_r,
                 gs_table-cgst,gs_table-sgst_r,gs_table-sgst,gs_table-igst_r,gs_table-igst,gs_footer-ttaxable,
                 gs_footer-tvalue,gs_footer-tcgst,gs_footer-tsgst,gs_footer-tigst, gs_table-tax,gs_footer-tot_tax.

      CONDENSE : gs_footer-tvalue,gs_footer-tcgst,gs_footer-tsgst,gs_footer-tigst,
                 gs_table-desc,gs_table-desc1,gs_table-hsn,gs_table-qty,gs_table-rate,gs_table-total,
                 gs_table-cgst_r,gs_table-cgst,gs_table-sgst,gs_table-sgst_r,gs_table-igst,
                 gs_table-igst_r,gs_footer-tax_amt.


      gs_footer-tqty = gs_footer-tqty + gs_table-qty.
      "Added by Siddharth for identical quantity sum

* CLEAR: lv_total_qty_check, lv_first_uom, lv_uom_identical.
*lv_uom_identical = abap_true.
*LOOP AT it_item INTO wa_item.
*
*  " Get normalized UoM (handle ZNO -> NOS conversion)
*  lv_normalized_uom = wa_item-PurchaseOrderQuantityUnit.
*  IF lv_normalized_uom = 'ZNO'.
*    lv_normalized_uom = 'NOS'.
*  ENDIF.
*
*  " First iteration - store reference UoM
*  IF sy-tabix = 1.
*    lv_first_uom = lv_normalized_uom.
*    " Sum the quantity
*    IF wa_item-QtyInPurchaseOrderPriceUnit IS NOT INITIAL.
*      lv_total_qty_check = lv_total_qty_check + wa_item-QtyInPurchaseOrderPriceUnit.
*    ENDIF.
*  ELSE.
*    " Check if current UoM matches the first one
*    IF lv_normalized_uom <> lv_first_uom.
*      " Different UoM found - set flag to FALSE
*      lv_uom_identical = abap_false.
*      EXIT. " No need to continue - we know they're different
*    ENDIF.
*    " Sum the quantity
*    IF wa_item-QtyInPurchaseOrderPriceUnit IS NOT INITIAL.
*      lv_total_qty_check = lv_total_qty_check + wa_item-QtyInPurchaseOrderPriceUnit.
*    ENDIF.
*  ENDIF.

*ENDLOOP.

*--- Format total quantity for footer display ---*
      IF lv_uom_identical = abap_true AND lv_total_qty_check > 0.
        " All UoM are identical - display total with UoM
        lv_final_total_qty = |{ lv_total_qty_check DECIMALS = 2 }|.
        CONDENSE lv_final_total_qty NO-GAPS.
        gs_footer-tqty = |{ lv_final_total_qty } { lv_first_uom }|.
      ELSE.
        " UoM are different - display blank (or 'Mixed UoM' if you prefer)
        gs_footer-tqty = ''.
      ENDIF.

      CONDENSE gs_footer-tqty.

      "ENDED HERE

*      IF wa_item-PurchaseOrderQuantityUnit = 'ZNO'.
*         wa_item-PurchaseOrderQuantityUnit = 'NOS'.
*       ENDIF.

      gs_table-qty = |{ gs_table-qty } { wa_item-purchaseorderquantityunit }|.

*      MOVE-CORRESPONDING gs_table TO wa_item2.
      wa_item2-sr_no2 = gs_table-sr_no.
      wa_item2-hsn    = gs_table-hsn.
      wa_item2-cgst   = gs_table-cgst.
      wa_item2-cgst_r = gs_table-cgst_r.
      wa_item2-sgst   = gs_table-sgst.
      wa_item2-sgst_r = gs_table-sgst_r.
      wa_item2-igst   = gs_table-igst.
      wa_item2-igst_r = gs_table-igst_r.
*      wa_item2-
      wa_item2-tax = gs_table-total.
      COLLECT wa_item2 INTO it_item2.
      CLEAR : wa_item2.

      lv_item = lv_item &&
                    |                    <Itemnode>| &&
                    |                        <Sr>{ gs_table-sr_no }</Sr>| &&
                    |                        <Table1>| &&
                    |                            <Row1>| &&
                    |                                <Desc>{ gs_table-desc }</Desc>| &&
                    |                            </Row1>| &&
                    |                            <Row2>| &&
                    |                                <Desc1>Batch/Lot No. { gs_table-desc1 }</Desc1>| &&
                    |                            </Row2>| &&
                    |                        </Table1>| &&
*                    |                        <Desc>{ gs_table-desc }</Desc>| &&
                    |                        <Hsn>{ gs_table-hsn }</Hsn>| &&
*                    |                        <Reason>{ gs_table-reason }</Reason>| &&
                    |                        <Qty>{ gs_table-qty }</Qty>| &&
                    |                        <Rate>{ gs_table-rate }</Rate>| &&
                    |                        <Total>{ gs_table-total }</Total>| &&
*                    |                        <Taxable>{ gs_table-tax }</Taxable>| &&
                    |                        <Cgstr>{ gs_table-cgst_r }</Cgstr>| &&
                    |                        <Cgstv>{ gs_table-cgst }</Cgstv>| &&
                    |                        <Sgstr>{ gs_table-sgst_r }</Sgstr>| &&
                    |                        <Sgstv>{ gs_table-sgst }</Sgstv>| &&
                    |                        <Igstr>{ gs_table-igst_r }</Igstr>| &&
                    |                        <Igstv>{ gs_table-igst }</Igstv>| &&
                    |                    </Itemnode>| ."&&
    ENDLOOP.

    IF  gs_footer-tvalue IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tvalue.
      gs_footer-tvalue = lv_dec9.
    ENDIF.
    IF  gs_footer-tcgst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tcgst.
      gs_footer-tcgst = lv_dec9.
    ENDIF.
    IF  gs_footer-tsgst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tsgst.
      gs_footer-tsgst = lv_dec9.
    ENDIF.
    IF  gs_footer-tigst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tigst.
      gs_footer-tigst = lv_dec9.
    ENDIF.

    lv_item = lv_item &&
                    |                    <Tfooter>| &&
                    |                        <Tqty>{ gs_footer-tqty }</Tqty>| &&
                    |                        <Tot_val>{ gs_footer-tvalue }</Tot_val>| &&
                    |                        <Tcgst>{ gs_footer-tcgst }</Tcgst>| &&
                    |                        <Tsgst>{ gs_footer-tsgst }</Tsgst>| &&
                    |                        <Tigst>{ gs_footer-tigst }</Tigst>| &&
                    |                    </Tfooter>| &&
                    |                </Items>| &&
                    |            </Table>| &&
                    |            <Table2>| &&
                    |                <Items2>| &&
                    |                    <Header2/>|." &&
*

*   CLEAR : lv_sr.
*   LOOP AT it_item INTO wa_item.
*
*      lv_sr = lv_sr + 1.
*
*      gs_table-sr_no = lv_sr.
*      gs_table-sr_no = |{ gs_table-sr_no ALPHA = OUT }|.
*
*
*      IF wa_item-QtyInPurchaseOrderPriceUnit IS NOT INITIAL.
*         clear lv_dec9.
*         lv_dec9 = wa_item-QtyInPurchaseOrderPriceUnit.
*         gs_table-qty = lv_dec9.
*      ENDIF.
*
*        TRY.
*            gs_table-rate =
*                           it_purchaseorderitemdex[ PurchaseOrder = wa_item-PurchaseOrder PurchaseOrderItem = wa_item-PurchaseOrderItem ]-netpriceamount.
*          CATCH cx_sy_itab_line_not_found.
*        ENDTRY.
*
*         clear lv_dec9.
*         lv_dec9 = gs_table-rate.
*          IF lv_dec9 IS NOT INITIAL.
**            gs_table-total = gs_table-qty * lv_dec9.
*            gs_table-tax   = gs_table-qty * lv_dec9.
*          ENDIF.
*
*
*         clear lv_dec9.
*
*       IF ls_tax-TaxCode = 'G1'.
*              gs_table-cgst_r = '2.500'.
*              gs_table-sgst_r = '2.500'.
*              gs_table-cgst   = gs_table-total * '0.025'.
*              gs_table-sgst   = gs_table-total * '0.025'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*        ELSEIF ls_tax-TaxCode = 'G0'.
*              gs_table-cgst_r = '0.000'.
*              gs_table-sgst_r = '0.000'.
*              gs_table-cgst   = gs_table-total * '0.000'.
*              gs_table-sgst   = gs_table-total * '0.000'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*        ELSEIF ls_tax-TaxCode = 'G2'.
*              gs_table-cgst_r = '6.000'.
*              gs_table-sgst_r = '6.000'.
*              gs_table-cgst   = gs_table-total * '0.06'.
*              gs_table-sgst   = gs_table-total * '0.06'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*        ELSEIF ls_tax-TaxCode = 'G3'.
*              gs_table-cgst_r = '9.000'.
*              gs_table-sgst_r = '9.000'.
*              gs_table-cgst   = gs_table-total * '0.09'.
*              gs_table-sgst   = gs_table-total * '0.09'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*        ELSEIF ls_tax-TaxCode = 'G4'.
*              gs_table-cgst_r = '14.000%'.
*              gs_table-sgst_r = '14.000%'.
*              gs_table-cgst   = gs_table-total * '0.14'.
*              gs_table-sgst   = gs_table-total * '0.14'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*        ELSEIF ls_tax-TaxCode = 'G5'.
*              gs_table-igst_r = '5.000%'.
*              gs_table-igst   = gs_table-total * '0.05'.
*              gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
*        ELSEIF ls_tax-TaxCode = 'G6'.
*              gs_table-igst_r = '12.000%'.
*              gs_table-igst   = gs_table-total * '0.12'.
*              gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
*        ELSEIF ls_tax-TaxCode = 'G7'.
*              gs_table-igst_r = '18.000%'.
*              gs_table-igst   = gs_table-total * '0.18'.
*              gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
*        ELSEIF ls_tax-TaxCode = 'G8'.
*              gs_table-igst_r = '28.000%'.
*              gs_table-igst   = gs_table-total * '0.28'.
*              gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
*        ELSEIF ls_tax-TaxCode = 'GA'.
*              gs_table-igst_r = '0.000%'.
*              gs_table-igst   = gs_table-total * '0.00'.
*              gs_footer-tigst  = gs_footer-tigst  + gs_table-igst.
*        ELSEIF ls_tax-TaxCode = 'GB'.
*              gs_table-cgst_r = '0.000%'.
*              gs_table-sgst_r = '0.000%'.
*              gs_table-cgst   = gs_table-total * '0.000'.
*              gs_table-sgst   = gs_table-total * '0.000'.
*              gs_footer-tcgst  = gs_footer-tcgst  + gs_table-cgst.
*              gs_footer-tsgst  = gs_footer-tsgst  + gs_table-sgst.
*       ENDIF.
*
*       gs_footer-tvalue = gs_footer-tvalue + gs_table-total.
*       gs_footer-tot_val  = gs_footer-tot_val  + gs_table-total + gs_table-cgst + gs_table-sgst + gs_table-igst.
*       gs_footer-tot_tax  = gs_footer-tot_tax  + gs_table-cgst + gs_table-sgst + gs_table-igst.
*
*       IF  gs_table-rate IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-rate.
*         gs_table-rate = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-cgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-cgst_r.
*         gs_table-cgst_r = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-sgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-sgst_r.
*         gs_table-sgst_r = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-igst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = gs_table-igst_r.
*         gs_table-igst_r = lv_dec9.
*       ENDIF.
*
*       IF  gs_table-tax IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         CONDENSE gs_footer-ttaxable.
*         lv_dec9 = gs_table-tax.
*         gs_footer-ttaxable = gs_footer-ttaxable + lv_dec9.
*       ENDIF.

    CLEAR : lv_sr,gs_footer-tot_tax.
    LOOP AT it_item2 INTO wa_item2.


      lv_sr = lv_sr + 1.

      gs_footer-tot_tax = gs_footer-tot_tax + wa_item2-tax.

      wa_item2-sr_no2 = lv_sr.
      wa_item2-sr_no2 = |{ wa_item2-sr_no2 ALPHA = OUT }|.

      CONDENSE : wa_item2-sr_no2,wa_item2-hsn,
                  wa_item2-cgst,wa_item2-cgst_r,
                 wa_item2-igst,wa_item2-igst_r,wa_item2-sgst,wa_item2-sgst_r.
*               wa_item2-tax.


      IF  wa_item2-tax IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = wa_item2-tax.
        wa_item2-tax = lv_dec9.
      ENDIF.

*       IF  wa_item2-cgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = wa_item2-cgst_r.
*         wa_item2-cgst_r = lv_dec9.
*       ENDIF.
*       IF  wa_item2-sgst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = wa_item2-sgst_r.
*         wa_item2-sgst_r = lv_dec9.
*       ENDIF.
*       IF  wa_item2-igst_r IS NOT INITIAL.
*         CLEAR : lv_dec9.
*         lv_dec9 = wa_item2-igst_r.
*         wa_item2-igst_r = lv_dec9.
*       ENDIF.

      IF  wa_item2-cgst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = wa_item2-cgst.
        wa_item2-cgst = lv_dec9.
      ENDIF.
      IF  wa_item2-sgst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = wa_item2-sgst.
        wa_item2-sgst = lv_dec9.
      ENDIF.
      IF  wa_item2-igst IS NOT INITIAL.
        CLEAR : lv_dec9.
        lv_dec9 = wa_item2-igst.
        wa_item2-igst = lv_dec9.
      ENDIF.

      lv_item = lv_item &&
                    |                    <Itemnode2>| &&
                    |                        <Sr2>{ wa_item2-sr_no2 }</Sr2>| &&
                    |                        <Hsn2>{ wa_item2-hsn }</Hsn2>| &&
                    |                        <Taxable>{ wa_item2-tax }</Taxable>| &&
                    |                        <Cgstr2>{ wa_item2-cgst_r }</Cgstr2>| &&
                    |                        <Cgstv2>{ wa_item2-cgst }</Cgstv2>| &&
                    |                        <Sgstr2>{ wa_item2-sgst_r }</Sgstr2>| &&
                    |                        <Sgstv2>{ wa_item2-sgst }</Sgstv2>| &&
                    |                        <Igstr2>{ wa_item2-igst_r }</Igstr2>| &&
                    |                        <Igstv2>{ wa_item2-igst }</Igstv2>| &&
                    |                    </Itemnode2>| ."&&


*      lv_item = lv_item &&
*                    |                    <Itemnode2>| &&
*                    |                        <Sr2>{ gs_table-sr_no }</Sr2>| &&
*                    |                        <Hsn2>{ gs_table-hsn }</Hsn2>| &&
*                    |                        <Taxable>{ gs_table-tax }</Taxable>| &&
*                    |                        <Cgstr2>{ gs_table-cgst_r }</Cgstr2>| &&
*                    |                        <Cgstv2>{ gs_table-cgst }</Cgstv2>| &&
*                    |                        <Sgstr2>{ gs_table-sgst_r }</Sgstr2>| &&
*                    |                        <Sgstv2>{ gs_table-sgst }</Sgstv2>| &&
*                    |                        <Igstr2>{ gs_table-igst_r }</Igstr2>| &&
*                    |                        <Igstv2>{ gs_table-igst }</Igstv2>| &&
*                    |                    </Itemnode2>| ."&&
      CLEAR : wa_item2.
    ENDLOOP.


    IF  gs_footer-tot_tax IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tot_tax.
      gs_footer-tot_tax = lv_dec9.
    ENDIF.
    IF  gs_footer-tcgst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tcgst.
      gs_footer-tcgst = lv_dec9.
    ENDIF.
    IF  gs_footer-tsgst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tsgst.
      gs_footer-tsgst = lv_dec9.
    ENDIF.
    IF  gs_footer-tigst IS NOT INITIAL.
      CLEAR : lv_dec9.
      lv_dec9 = gs_footer-tigst.
      gs_footer-tigst = lv_dec9.
    ENDIF.

    lv_item = lv_item &&
                  |                    <Tfooter2>| &&
                  |                        <Ttaxable>{ gs_footer-tot_tax }</Ttaxable>| &&
                  |                        <Tcgst2>{ gs_footer-tcgst }</Tcgst2>| &&
                  |                        <Tsgst2>{ gs_footer-tsgst }</Tsgst2>| &&
                  |                        <Tigst2>{ gs_footer-tigst }</Tigst2>| &&
                  |                    </Tfooter2>| &&
                  |                </Items2>| &&
                  |            </Table2>|." &&


*** Amount in Words for Total Value
    CLEAR iv_num.
    iv_num = gs_footer-tot_val.

    CONDENSE iv_num.
    IF iv_num IS NOT INITIAL
      AND iv_num LT 0.
      iv_num = iv_num * -1.
    ENDIF.
    IF iv_num IS INITIAL.
      RETURN.
    ENDIF.

    lt_d = VALUE #(  (  num = 0 word = 'Zero' )
    (  num = 1 word = 'One' )
    (  num = 2 word = 'Two' )
    (  num = 3 word = 'Three' )
    (  num = 4 word = 'Four' )
    (  num = 5 word = 'Five' )
    (  num = 6 word = 'Six' )
    (  num = 7 word = 'Seven' )
    (  num = 8 word = 'Eight' )
    (  num = 9 word = 'Nine' )
    (  num = 10 word = 'Ten' )
    (  num = 11 word = 'Eleven' )
      (  num = 12 word = 'Twelve' )
        (  num = 13 word = 'Thirteen' )
          (  num = 14 word = 'Fourteen' )
            (  num = 15 word = 'Fifteen' )
              (  num = 16 word = 'Sixteen' )
                (  num = 17 word = 'Seventeen' )

                (  num = 18 word = 'Eighteen' )
                (  num = 19 word = 'Nineteen' )
                  (  num = 20 word = 'Twenty' )
                    (  num = 30 word = 'Thirty' )
                      (  num = 40 word = 'Fourty' )
                        (  num = 50 word = 'Fifty' )
                          (  num = 60 word = 'Sixty' )
                            (  num = 70 word = 'Seventy' )
                              (  num = 80 word = 'Eighty' )
                               (  num = 90 word = 'Ninety' )

    ).

*    ls_h-num = 100.
*    ls_h-word1 = 'Hundred'.
*    ls_h-word2 = 'Hundred and'.
*
*    ls_k-num = ls_h-num * 10.
*    ls_k-word1 = 'Thousand'.
*    ls_k-word2 = 'Thousand'.
*
*    ls_m-num = ls_k-num * 1000.
*    ls_m-word1 = 'Million'.
*    ls_m-word2 = 'Million'.
*
*    ls_b-num = ls_m-num * 1000.
*    ls_b-word1 = 'Billion'.
*    ls_b-word2 = 'Billion'.

*    Use the following if this is required in Lakhs/Crores instead of Millions/Billions
*
    ls_h-num = 100.
    ls_h-word1 = 'Hundred'.
    ls_h-word2 = 'Hundred'.

    ls_k-num = ls_h-num * 10.
    ls_k-word1 = 'Thousand'.
    ls_k-word2 = 'Thousand'.

    ls_m-num = ls_k-num * 100.
    ls_m-word1 = 'Lakh'.
    ls_m-word2 = 'Lakh'.

    ls_b-num = ls_m-num * 100.
    ls_b-word1 = 'Crore'.
    ls_b-word2 = 'Crore'.

    SPLIT iv_num AT '.' INTO lv_inp1 lv_inp2.

    lv_int = lv_inp1.
    lv_wholenum = lv_int.

    IF iv_level IS INITIAL.
      IF lv_inp2 IS NOT INITIAL.
        CONDENSE lv_inp2.
        lv_dec_s   = lv_inp2.
        lv_dec     = lv_inp2.
      ENDIF.
    ENDIF.
    iv_level = iv_level + 1.

*    SELECT * FROM yy1_bo_amount_in_words INTO TABLE @DATA(lt_d).

*   Whole Number converted to Words
    IF lt_d IS NOT INITIAL.
      IF lv_int <= 20.
        READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
        rv_words =  ls_d-word .
      ELSEIF lv_int < 100 AND lv_int > 20.
        DATA(mod) = lv_int MOD 10.
        DATA(floor) = floor( lv_int DIV 10 ).
        IF mod = 0.
          READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
          rv_words = ls_d-word.
        ELSE.
          READ TABLE lt_d  INTO ls_d WITH KEY num = floor * 10.
          DATA(pos1) = ls_d-word.
          READ TABLE lt_d  INTO ls_d WITH KEY num = mod.
          DATA(pos2) = ls_d-word.
          rv_words = |{ pos1 } | && |{ pos2 } |.
        ENDIF.
      ELSE.
        IF lv_int  < ls_k-num.
          ls_o = ls_h.
        ELSEIF lv_int < ls_m-num.
          ls_o = ls_k.
        ELSEIF lv_int < ls_b-num.
          ls_o = ls_m.
        ELSE.
          ls_o = ls_b.
        ENDIF.
        mod = lv_int MOD ls_o-num.
        floor = floor( iv_num DIV ls_o-num ).
        lv_inp1 = floor.
        lv_inp2 = mod.   "" Commented HC 05.03.2025

        IF mod = 0.
          DATA(output2) = num2words( EXPORTING iv_num  = lv_inp1
                                     CHANGING iv_level = iv_level ).
          rv_words =  |{ output2 } | && |{ ls_o-word1 } |.
        ELSE.
          output2 = num2words( EXPORTING iv_num   = lv_inp1
                               CHANGING  iv_level = iv_level ).
          DATA(output3) = num2words( EXPORTING iv_num  = lv_inp2
                                     CHANGING iv_level = iv_level ).
          rv_words = |{ output2 } | && |{ ls_o-word2 } | && |{ output3 } |.
        ENDIF.
      ENDIF.

      iv_level = iv_level - 1.
      IF iv_level IS INITIAL.
*       "Dollars" is base monetary unit used in this sample,
*       but this could change as per the currency of the scenario.
*       It must be ensured that relative fractional monetary unit
*       shall be updated later in the code relative to the base unit
*        rv_words = |{ rv_words } Rupees|.
        rv_words = |Rupees { rv_words }|.
        IF lv_dec <= 20.
          READ TABLE lt_d REFERENCE INTO DATA(ls_d2) WITH KEY num = lv_dec.
          IF sy-subrc = 0.
            lv_dec_words = |{ ls_d2->word }|.
          ENDIF.
        ELSEIF lv_dec < 100 AND lv_dec > 20.
          DATA(mod1) = lv_dec MOD 10.
          DATA(floor1) = floor( lv_dec DIV 10 ).
          IF mod1 = 0.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = lv_dec.
            IF sy-subrc = 0.
              lv_dec_words = ls_d2->word.
            ENDIF.
          ELSE.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = floor1 * 10.
            IF sy-subrc = 0.
              DATA(pos1_d) = ls_d2->word.
            ENDIF.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = mod1.
            IF sy-subrc = 0.
              DATA(pos2_d) = ls_d2->word.
            ENDIF.
            IF pos1_d IS NOT INITIAL AND pos2_d IS NOT INITIAL.
              lv_dec_words = |{ pos1_d } | && |{ pos2_d } |.
            ENDIF.
          ENDIF.
        ENDIF.
*       Since "Dollars" was used for base monetary unit, "Cents"
*       has been used as fractional monetary unit in the code below
*       This can be handled dynamically as well based on the requirement
        rv_words = |{ rv_words } And { lv_dec_words } Paise Only |.
        CONDENSE rv_words.
      ENDIF.
*      RETURN.
    ENDIF.

    gs_footer-twords = rv_words.

*** Amount in Words for total tax
    CLEAR iv_num.
*    iv_num = gs_footer-tot_tax.
    iv_num = gs_footer-tax_amt.

    CONDENSE iv_num.
    IF iv_num IS NOT INITIAL
      AND iv_num LT 0.
      iv_num = iv_num * -1.
    ENDIF.
    IF iv_num IS INITIAL.
      RETURN.
    ENDIF.

    lt_d = VALUE #(  (  num = 0 word = 'Zero' )
    (  num = 1 word = 'One' )
    (  num = 2 word = 'Two' )
    (  num = 3 word = 'Three' )
    (  num = 4 word = 'Four' )
    (  num = 5 word = 'Five' )
    (  num = 6 word = 'Six' )
    (  num = 7 word = 'Seven' )
    (  num = 8 word = 'Eight' )
    (  num = 9 word = 'Nine' )
    (  num = 10 word = 'Ten' )
    (  num = 11 word = 'Eleven' )
      (  num = 12 word = 'Twelve' )
        (  num = 13 word = 'Thirteen' )
          (  num = 14 word = 'Fourteen' )
            (  num = 15 word = 'Fifteen' )
              (  num = 16 word = 'Sixteen' )
                (  num = 17 word = 'Seventeen' )

                (  num = 18 word = 'Eighteen' )
                (  num = 19 word = 'Nineteen' )
                  (  num = 20 word = 'Twenty' )
                    (  num = 30 word = 'Thirty' )
                      (  num = 40 word = 'Fourty' )
                        (  num = 50 word = 'Fifty' )
                          (  num = 60 word = 'Sixty' )
                            (  num = 70 word = 'Seventy' )
                              (  num = 80 word = 'Eighty' )
                               (  num = 90 word = 'Ninety' )

    ).

*    ls_h-num = 100.
*    ls_h-word1 = 'Hundred'.
*    ls_h-word2 = 'Hundred and'.
*
*    ls_k-num = ls_h-num * 10.
*    ls_k-word1 = 'Thousand'.
*    ls_k-word2 = 'Thousand'.
*
*    ls_m-num = ls_k-num * 1000.
*    ls_m-word1 = 'Million'.
*    ls_m-word2 = 'Million'.
*
*    ls_b-num = ls_m-num * 1000.
*    ls_b-word1 = 'Billion'.
*    ls_b-word2 = 'Billion'.

*    Use the following if this is required in Lakhs/Crores instead of Millions/Billions
*
    ls_h-num = 100.
    ls_h-word1 = 'Hundred'.
    ls_h-word2 = 'Hundred'.

    ls_k-num = ls_h-num * 10.
    ls_k-word1 = 'Thousand'.
    ls_k-word2 = 'Thousand'.

    ls_m-num = ls_k-num * 100.
    ls_m-word1 = 'Lakh'.
    ls_m-word2 = 'Lakh'.

    ls_b-num = ls_m-num * 100.
    ls_b-word1 = 'Crore'.
    ls_b-word2 = 'Crore'.

    SPLIT iv_num AT '.' INTO lv_inp1 lv_inp2.

    lv_int = lv_inp1.
    lv_wholenum = lv_int.

    IF iv_level IS INITIAL.
      IF lv_inp2 IS NOT INITIAL.
        CONDENSE lv_inp2.
        lv_dec_s   = lv_inp2.
        lv_dec     = lv_inp2.
      ENDIF.
    ENDIF.
    iv_level = iv_level + 1.

*    SELECT * FROM yy1_bo_amount_in_words INTO TABLE @DATA(lt_d).

*   Whole Number converted to Words
    IF lt_d IS NOT INITIAL.
      IF lv_int <= 20.
        READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
        rv_words =  ls_d-word .
      ELSEIF lv_int < 100 AND lv_int > 20.
        CLEAR : mod,floor,pos1,pos2,output2,output3.
        mod = lv_int MOD 10.
        floor = floor( lv_int DIV 10 ).
        IF mod = 0.
          READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
          rv_words = ls_d-word.
        ELSE.
          READ TABLE lt_d  INTO ls_d WITH KEY num = floor * 10.
          pos1 = ls_d-word.
          READ TABLE lt_d  INTO ls_d WITH KEY num = mod.
          pos2 = ls_d-word.
          rv_words = |{ pos1 } | && |{ pos2 } |.
        ENDIF.
      ELSE.
        IF lv_int  < ls_k-num.
          ls_o = ls_h.
        ELSEIF lv_int < ls_m-num.
          ls_o = ls_k.
        ELSEIF lv_int < ls_b-num.
          ls_o = ls_m.
        ELSE.
          ls_o = ls_b.
        ENDIF.
        mod = lv_int MOD ls_o-num.
        floor = floor( iv_num DIV ls_o-num ).
        lv_inp1 = floor.
        lv_inp2 = mod.   "" Commented HC 05.03.2025

        IF mod = 0.
          output2 = num2words( EXPORTING iv_num  = lv_inp1
                                     CHANGING iv_level = iv_level ).
          rv_words =  |{ output2 } | && |{ ls_o-word1 } |.
        ELSE.
          output2 = num2words( EXPORTING iv_num   = lv_inp1
                               CHANGING  iv_level = iv_level ).
          output3 = num2words( EXPORTING iv_num  = lv_inp2
                                     CHANGING iv_level = iv_level ).
          rv_words = |{ output2 } | && |{ ls_o-word2 } | && |{ output3 } |.
        ENDIF.
      ENDIF.

      iv_level = iv_level - 1.
      IF iv_level IS INITIAL.
*       "Dollars" is base monetary unit used in this sample,
*       but this could change as per the currency of the scenario.
*       It must be ensured that relative fractional monetary unit
*       shall be updated later in the code relative to the base unit
*        rv_words = |{ rv_words } Rupees|.
        rv_words = |Rupees { rv_words }|.
        IF lv_dec <= 20.
          CLEAR : ls_d2,mod1,floor1,pos1_d,pos2_d.
          READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = lv_dec.
          IF sy-subrc = 0.
            lv_dec_words = |{ ls_d2->word }|.
          ENDIF.
        ELSEIF lv_dec < 100 AND lv_dec > 20.
          mod1 = lv_dec MOD 10.
          floor1 = floor( lv_dec DIV 10 ).
          IF mod1 = 0.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = lv_dec.
            IF sy-subrc = 0.
              lv_dec_words = ls_d2->word.
            ENDIF.
          ELSE.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = floor1 * 10.
            IF sy-subrc = 0.
              pos1_d = ls_d2->word.
            ENDIF.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = mod1.
            IF sy-subrc = 0.
              pos2_d = ls_d2->word.
            ENDIF.
            IF pos1_d IS NOT INITIAL AND pos2_d IS NOT INITIAL.
              lv_dec_words = |{ pos1_d } | && |{ pos2_d } |.
            ENDIF.
          ENDIF.
        ENDIF.
*       Since "Dollars" was used for base monetary unit, "Cents"
*       has been used as fractional monetary unit in the code below
*       This can be handled dynamically as well based on the requirement
        rv_words = |{ rv_words } And { lv_dec_words } Paise Only |.
        CONDENSE rv_words.
      ENDIF.
*      RETURN.
    ENDIF.

    gs_footer-taxwords = rv_words.


    CONDENSE : gs_footer-tvalue,gs_footer-tcgst,gs_footer-tsgst,gs_footer-tigst,gs_footer-tvalue,
               gs_footer-twords,gs_footer-taxwords,gs_footer-remarks,gs_footer-cname2,gs_footer-tot_val,gs_footer-tot_tax.
    CONDENSE : gs_footer-twords,gs_footer-taxwords,gs_footer-remarks,gs_footer-cname2,
               gs_footer-tot_val,gs_footer-reason,gs_footer-truck.

    lv_footer =
                    |            <Footers>| &&
                    |                <Twords>{ gs_footer-twords }</Twords>| &&
                    |                <Taxwords>{ gs_footer-taxwords }</Taxwords>| &&
                    |                <Remarks>{ gs_footer-remarks }</Remarks>| &&
                    |                <Cname2>{ gs_footer-cname2 }</Cname2>| &&
                    |                <Tvalue>{ gs_footer-tot_val }</Tvalue>| &&
                    |                <Reason>{ gs_footer-reason }</Reason>| &&
                    |                <Truck>{ gs_footer-truck }</Truck>| &&
                    |            </Footers>| &&
                    |        </Body>| &&
                    |    </Main>| &&
                    |</form1>|." &&


    lv_xml = |{ lv_header }{ lv_item }{ lv_footer }|.

    REPLACE ALL OCCURRENCES OF 'ü' IN lv_xml WITH 'u'.
    REPLACE ALL OCCURRENCES OF '&' IN lv_xml WITH 'and'.

    IF wa_companycode-companycode = '1000'.

      CALL METHOD zadobe_call=>getpdf
        EXPORTING
          template = 'ZDEBIT_NOTE_1000/ZDEBIT_NOTE_1000'
          xmldata  = lv_xml
        RECEIVING
          result   = DATA(lv_result).

    ELSEIF wa_companycode-companycode = '2000'.

      CALL METHOD zadobe_call=>getpdf
        EXPORTING
          template = 'ZDEBIT_NOTE_2000/ZDEBIT_NOTE_2000'
          xmldata  = lv_xml
        RECEIVING
          result   = lv_result.

    ELSEIF wa_companycode-companycode = '3000'.

      CALL METHOD zadobe_call=>getpdf
        EXPORTING
          template = 'ZDEBIT_NOTE_3000/ZDEBIT_NOTE_3000'
          xmldata  = lv_xml
        RECEIVING
          result   = lv_result.

    ELSEIF wa_companycode-companycode = '4000'.

      CALL METHOD zadobe_call=>getpdf
        EXPORTING
          template = 'ZDEBIT_NOTE_4000/ZDEBIT_NOTE_4000'
          xmldata  = lv_xml
        RECEIVING
          result   = lv_result.

    ENDIF.

    IF lv_result IS NOT INITIAL.

      pdf_64 = lv_result.

*      gw_exp_inv-invno  = gs_header-invno.
*      gw_exp_inv-base64 = lv_result.
*
*      MODIFY zsd_exp_invoice FROM @gw_exp_inv .
*      CLEAR : gw_exp_inv.
*

*      DATA : wa_data TYPE zsd_exp_invoice.
*
*      wa_data-invno  = io_billingdoc.
*      wa_data-base64 = lv_result.
*
*      MODIFY zsd_exp_invoice FROM @wa_data.

*       out->write( 'Pdf Generated' ).

    ENDIF.


  ENDMETHOD.


  METHOD num2words.
    TYPES: BEGIN OF str_d,
             num   TYPE i,
             word1 TYPE string,
             word2 TYPE string,
           END OF str_d.
    TYPES : BEGIN OF ty_value,
              num  TYPE i,
              word TYPE c LENGTH 20,
            END OF ty_value.
    DATA : lt_d TYPE TABLE OF    ty_value,
           ls_d TYPE  ty_value.

    DATA: ls_h TYPE str_d,
          ls_k TYPE str_d,
          ls_m TYPE str_d,
          ls_b TYPE str_d,
          ls_t TYPE str_d,
          ls_o TYPE str_d.

    DATA lv_int TYPE i.
    DATA lv_int1 TYPE i.
    DATA lv_int2 TYPE i.
    DATA lv_dec_s TYPE string.
    DATA lv_dec   TYPE i.
    DATA lv_wholenum TYPE i.
    DATA lv_inp1 TYPE string.
    DATA lv_inp2 TYPE string.
    DATA lv_dec_words TYPE c LENGTH 255.

    IF iv_num IS INITIAL.
      RETURN.
    ENDIF.
    lt_d = VALUE #(  (  num = 0 word = 'Zero' )
  (  num = 1 word = 'One' )
  (  num = 2 word = 'Two' )
  (  num = 3 word = 'Three' )
  (  num = 4 word = 'Four' )
  (  num = 5 word = 'Five' )
  (  num = 6 word = 'Six' )
  (  num = 7 word = 'Seven' )
  (  num = 8 word = 'Eight' )
  (  num = 9 word = 'Nine' )
  (  num = 10 word = 'Ten' )
  (  num = 11 word = 'Eleven' )
    (  num = 12 word = 'Twelve' )
      (  num = 13 word = 'Thirteen' )
        (  num = 14 word = 'Fourteen' )
          (  num = 15 word = 'Fifteen' )
            (  num = 16 word = 'Sixteen' )
              (  num = 17 word = 'Seventeen' )

              (  num = 18 word = 'Eighteen' )
              (  num = 19 word = 'Nineteen' )
                (  num = 20 word = 'Twenty' )
                  (  num = 30 word = 'Thirty' )
                    (  num = 40 word = 'Fourty' )
                      (  num = 50 word = 'Fifty' )
                        (  num = 60 word = 'Sixty' )
                          (  num = 70 word = 'Seventy' )
                            (  num = 80 word = 'Eighty' )
                             (  num = 90 word = 'Ninety' )






  ).

*    ls_h-num = 100.
*    ls_h-word1 = 'Hundred'.
*    ls_h-word2 = 'Hundred and'.
*
*    ls_k-num = ls_h-num * 10.
*    ls_k-word1 = 'Thousand'.
*    ls_k-word2 = 'Thousand'.
*
*    ls_m-num = ls_k-num * 1000.
*    ls_m-word1 = 'Million'.
*    ls_m-word2 = 'Million'.
*
*    ls_b-num = ls_m-num * 1000.
*    ls_b-word1 = 'Billion'.
*    ls_b-word2 = 'Billion'.

*    Use the following if this is required in Lakhs/Crores instead of Millions/Billions
*
    ls_h-num = 100.
    ls_h-word1 = 'Hundred'.
    ls_h-word2 = 'Hundred and'.

    ls_k-num = ls_h-num * 10.
    ls_k-word1 = 'Thousand'.
    ls_k-word2 = 'Thousand'.

    ls_m-num = ls_k-num * 100.
    ls_m-word1 = 'Lakh'.
    ls_m-word2 = 'Lakh'.

    ls_b-num = ls_m-num * 100.
    ls_b-word1 = 'Crore'.
    ls_b-word2 = 'Crore'.

    SPLIT iv_num AT '.' INTO lv_inp1 lv_inp2.

    lv_int = lv_inp1.
    lv_wholenum = lv_int.

    IF iv_level IS INITIAL.
      IF lv_inp2 IS NOT INITIAL.
        CONDENSE lv_inp2.
        lv_dec_s   = lv_inp2.
        lv_dec     = lv_inp2.
      ENDIF.
    ENDIF.
    iv_level = iv_level + 1.

*    SELECT * FROM yy1_bo_amount_in_words INTO TABLE @DATA(lt_d).

*   Whole Number converted to Words
    IF lt_d IS NOT INITIAL.
      IF lv_int <= 20.
        READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
        rv_words =  ls_d-word .
      ELSEIF lv_int < 100 AND lv_int > 20.
        DATA(mod) = lv_int MOD 10.
        DATA(floor) = floor( lv_int DIV 10 ).
        IF mod = 0.
          READ TABLE lt_d  INTO ls_d WITH KEY num = lv_int.
          rv_words = ls_d-word.
        ELSE.
          READ TABLE lt_d  INTO ls_d WITH KEY num = floor * 10.
          DATA(pos1) = ls_d-word.
          READ TABLE lt_d  INTO ls_d WITH KEY num = mod.
          DATA(pos2) = ls_d-word.
          rv_words = |{ pos1 } | && |{ pos2 } |.
        ENDIF.
      ELSE.
        IF lv_int  < ls_k-num.
          ls_o = ls_h.
        ELSEIF lv_int < ls_m-num.
          ls_o = ls_k.
        ELSEIF lv_int < ls_b-num.
          ls_o = ls_m.
        ELSE.
          ls_o = ls_b.
        ENDIF.
        mod = lv_int MOD ls_o-num.
        floor = floor( iv_num DIV ls_o-num ).
        lv_inp1 = floor.
        lv_inp2 = mod.

        IF mod = 0.
          DATA(output2) = num2words( EXPORTING iv_num  = lv_inp1
                                     CHANGING iv_level = iv_level ).
          rv_words =  |{ output2 } | && |{ ls_o-word1 } |.
        ELSE.
          output2 = num2words( EXPORTING iv_num   = lv_inp1
                               CHANGING  iv_level = iv_level ).
          DATA(output3) = num2words( EXPORTING iv_num  = lv_inp2
                                     CHANGING iv_level = iv_level ).
          rv_words = |{ output2 } | && |{ ls_o-word2 } | && |{ output3 } |.
        ENDIF.
      ENDIF.

      iv_level = iv_level - 1.
      IF iv_level IS INITIAL.
*       "Dollars" is base monetary unit used in this sample,
*       but this could change as per the currency of the scenario.
*       It must be ensured that relative fractional monetary unit
*       shall be updated later in the code relative to the base unit
        rv_words = |{ rv_words } Rupees|.
        IF lv_dec <= 20.
          READ TABLE lt_d REFERENCE INTO DATA(ls_d2) WITH KEY num = lv_dec.
          IF sy-subrc = 0.
            lv_dec_words = |{ ls_d2->word }|.
          ENDIF.
        ELSEIF lv_dec < 100 AND lv_dec > 20.
          DATA(mod1) = lv_dec MOD 10.
          DATA(floor1) = floor( lv_dec DIV 10 ).
          IF mod1 = 0.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = lv_dec.
            IF sy-subrc = 0.
              lv_dec_words = ls_d2->word.
            ENDIF.
          ELSE.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = floor1 * 10.
            IF sy-subrc = 0.
              DATA(pos1_d) = ls_d2->word.
            ENDIF.
            READ TABLE lt_d REFERENCE INTO ls_d2 WITH KEY num = mod1.
            IF sy-subrc = 0.
              DATA(pos2_d) = ls_d2->word.
            ENDIF.
            IF pos1_d IS NOT INITIAL AND pos2_d IS NOT INITIAL.
              lv_dec_words = |{ pos1_d } | && |{ pos2_d } |.
            ENDIF.
          ENDIF.
        ENDIF.
*       Since "Dollars" was used for base monetary unit, "Cents"
*       has been used as fractional monetary unit in the code below
*       This can be handled dynamically as well based on the requirement
        rv_words = |{ rv_words } { lv_dec_words } Paise Only |.
        CONDENSE rv_words.
      ENDIF.
*      RETURN.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
