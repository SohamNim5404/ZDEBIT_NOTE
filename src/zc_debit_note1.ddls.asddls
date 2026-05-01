@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View'
@Metadata.allowExtensions: true 
define root view entity zc_debit_note1 as projection on ZI_DEBIT_NOTE1
{
    key SupplierInvoice,
    postingdate,
    supplierinvoiceidbyinvcgparty,
    invoicingparty,
    fiscalyear,
    companycode,
    base64,
    m_ind
}
