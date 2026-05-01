@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_DEBIT_NOTE1  as select from    I_SupplierInvoiceAPI01 as a
    left outer join ztb_debit_note        as b on a.SupplierInvoice = b.supplierinvoice
{
  key a.SupplierInvoice,
    a.postingdate,
    a.supplierinvoiceidbyinvcgparty,
    a.invoicingparty,
    a.fiscalyear,
    a.companycode,
      b.base64_3 as base64,
      b.m_ind
}
