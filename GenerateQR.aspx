<%@ Page Title="" Language="C#" MasterPageFile="~/alankarTheme.Master" AutoEventWireup="true" CodeBehind="GenerateQR.aspx.cs" Inherits="AlankarNewDesign.GenerateQR" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script type="text/javascript">
        function GenerateQRCode() {
            var txtInvNo = document.getElementById('txtInvNo');
            var invNo = txtInvNo.value;
            //Add validation of invNo check if empty if not then call Generate QRCode function..
            if (invNo) {
                PageMethods.ValidateInvoiceNo(invNo, function (response) {
                    if (response === true) {
                        // PageMethods.GenerateQRCode(invNo, OnSuccess, OnFailure);
                        fetchInvoiceDetails();
                    } else {
                        alert('Enter valid invoice number!');
                        txtInvNo.value = '';
                        txtInvNo.focus();
                      
                    }
                })
            }
            else {
                alert('Pls enter invoice number!');
            }
            
        }
        function OnSuccess(response) {
            var img = document.createElement('img');
            img.src = '.'+response;
            img.id = "imgQRCode";
            // इमेज स्टाइल सेट करा
            img.style.width = "100%"; // div च्या संपूर्ण रुंदीभर दिसेल
            img.style.height = "auto"; // Aspect Ratio मेन्टेन राहील
            img.style.display = "block"; // Extra space काढण्यासाठी
            img.style.borderRadius = "10px"; // कोपरे गोलसर करण्यासाठी
            img.style.objectFit = "contain"; // इमेज पूर्ण दिसेल, कापली जाणार नाही
            document.getElementById('divQRCode').appendChild(img);
        }
        function OnFailure(error) {
            console.log(error);
            alert(error.get_message());
        }

        function fetchInvoiceDetails() {
            var poNumber = document.getElementById("txtInvNo").value.trim();

            // Call ASP.NET PageMethod
            PageMethods.GetInvoiceDetails(poNumber, function (response) {
                console.log(response);
                var responseData = JSON.parse(response);

                if (responseData.success) {
                    var data = responseData.data;

                    // 🔹 Fill Form Fields
                    document.getElementById("tmlPoNumber").value = data.TMLPONumber;
                    document.getElementById("poOrderItemNo").value = data.POOrderItemNo;
                    document.getElementById("invoicePartQty").value = data.PartQty;
                    document.getElementById("gstInvoiceNo").value = data.GSTInvoiceNo;
                    document.getElementById("invoiceDate").value = data.InvoiceDate;
                    document.getElementById("grossRate").value = data.GrossRate.toFixed(2);
                    document.getElementById("netRate").value = data.NetRate.toFixed(2);
                    document.getElementById("vendorCode").value = data.VendorCode;
                    document.getElementById("invoicePartNumber").value = data.InvoicePartNumber;
                    document.getElementById("taxCGST").value = data.TaxCGST.toFixed(2);
                    document.getElementById("taxSGST").value = data.TaxSGST.toFixed(2);
                    document.getElementById("taxIGST").value = data.TaxIGST.toFixed(2);
                    document.getElementById("taxUGST").value = data.TaxUGST;
                    document.getElementById("taxRateCGST").value = data.TaxRateCGST.toFixed(2);
                    document.getElementById("taxRateSGST").value = data.TaxRateSGST.toFixed(2);
                    document.getElementById("taxRateIGST").value = data.TaxRateIGST.toFixed(2);
                    document.getElementById("taxRateUGST").value = data.TaxRateUGST;
                    document.getElementById("cess").value = data.Cess;
                    document.getElementById("totalInvoiceValue").value = data.TotalValue;
                    document.getElementById("hsnSacCode").value = data.HSNCode;
                } else {
                    alert("No data found for this Invoice Number.");
                }
            }, function (error) {
                console.error("Error fetching invoice details:", error);
                alert("Error fetching details.");
            });
        }

        function concatenateInputs() {
            var fields = [
                "tmlPoNumber", "poOrderItemNo", "invoicePartQty", "gstInvoiceNo",
                "invoiceDate", "grossRate", "netRate", "vendorCode", "invoicePartNumber",
                "taxCGST", "taxSGST", "taxIGST", "taxUGST", "taxRateCGST", "taxRateSGST",
                "taxRateIGST", "taxRateUGST", "cess", "totalInvoiceValue", "hsnSacCode"
            ];

            // 🔹 Get Values from Input Boxes
            var concatenatedString = fields.map(id => document.getElementById(id).value.trim()).join(",");

            PageMethods.GenerateQRCode(concatenatedString, OnSuccess, OnFailure);
            // 🔹 Show Concatenated String in Alert and Console
          //  console.log("Concatenated String:", concatenatedString);
            //alert("Concatenated Data: " + concatenatedString)
        }

        function getImageUrl() {
            var qrImage = document.getElementById("imgQRCode"); // इमेज एलिमेंट मिळवा
            if (qrImage && qrImage.src) {
                return qrImage.src; // URL परत करा
            } else {
                alert("No Image Found!");
                return null;
            }
        }

        function downloadQRCode() {
            var imageUrl = getImageUrl(); // QR कोडचा URL मिळवा
            var txtInvNo = document.getElementById('txtInvNo').value;
            if (imageUrl) {
                var link = document.createElement("a"); // `<a>` टॅग तयार करा
                link.href = imageUrl;
                link.download = "QR" + txtInvNo + ".png"; // डाउनलोड होणाऱ्या फाईलचे नाव
                document.body.appendChild(link);
                link.click(); // क्लिक इव्हेंट ट्रिगर करा
                document.body.removeChild(link);
            }
        }

    </script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" EnablePageMethods="true" runat="server"></asp:ScriptManager>

    <div class="container" style="padding-top: 20px;">
        <div class="row">
            <div class="col-sm-4">
                <h4 style="color: #1e6099;">Generate QR-Code</h4>
            </div>
        </div>
        <div class="row" style="border: 1px solid #E7E7E7;"></div>
        <div class="row" style="padding-top: 20px;">
            <div class="form-inline">
                <div class="form-group" style="display: inline-grid;">
                    <div style="padding-left: 20px;">
                        <b>INVOICE NO.</b>
                    </div>
                    <div class="col-sm-2">
                        <input type="text" id="txtInvNo" class="input-sm form-control" />
                    </div>


                </div>
                <div class="form-group">
                    <div style="padding-left: 20px;">
                        <b>&nbsp</b>
                    </div>
                    <div class="col-sm-2">
                        <button type="button" accesskey="s" class="btn btn-primary" id="btnGenerate" onclick="GenerateQRCode();">Search</button>
                    </div>
                </div>

            </div>



        </div>
         <div class="container">
        
        <div class="row">
            <!-- Left Section: Form -->
            <div class="col-md-8">
                <h4  style="color: #1e6099;" class="text-center">Required Details for QR-Code</h4>
                <div class="row" style="border: 1px solid #E7E7E7;"></div>

                
                    <div class="row" style="padding-top:20px;">
                        <div class="col-md-3">
                            <label>TML PO Number</label>
                            <input type="text" id="tmlPoNumber" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>TML PO Line Item No.</label>
                            <input type="text" id="poOrderItemNo" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Vendor Invoice Part Qty</label>
                            <input type="text" id="invoicePartQty" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Vendor GST Invoices No</label>
                            <input type="text" id="gstInvoiceNo" class="input-sm form-control">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-3">
                            <label>Vendor Invoice Date</label>
                            <input type="text" id="invoiceDate"  class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Vendor Invoice Basic / Gross Rate</label>
                            <input type="text" id="grossRate" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Vendor Invoice Net Rate</label>
                            <input type="text" id="netRate" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Vendor Code</label>
                            <input type="text" id="vendorCode" class="input-sm form-control">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-3">
                            <label>Item Code from Invoice</label>
                            <input type="text" id="invoicePartNumber" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Values CGST</label>
                            <input type="text" id="taxCGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Values SGST</label>
                            <input type="text" id="taxSGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Values IGST</label>
                            <input type="text" id="taxIGST" class="input-sm form-control">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-3">
                            <label>Tax Values UGST</label>
                            <input type="text" id="taxUGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Rates CGST %</label>
                            <input type="text" id="taxRateCGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Rates SGST %</label>
                            <input type="text" id="taxRateSGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Tax Rates IGST %</label>
                            <input type="text" id="taxRateIGST" class="input-sm form-control">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-3">
                            <label>Tax Rates UGST %</label>
                            <input type="text" id="taxRateUGST" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Cess</label>
                            <input type="text" id="cess" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>Total Invoice Value</label>
                            <input type="text" id="totalInvoiceValue" class="input-sm form-control">
                        </div>
                        <div class="col-md-3">
                            <label>HSN / SAC Code</label>
                            <input type="text" id="hsnSacCode" class="input-sm form-control">
                        </div>
                    </div>

                    <div class="row text-center" style="margin-top: 20px;">
                        <button type="button" onclick="concatenateInputs();" class="btn btn-primary">Generate</button>
                        <button type="reset" class="btn btn-default">Reset</button>
                    </div>
                
            </div>

            <!-- Right Section: QR Code -->
            <div class="col-md-4 text-center">
                <h4>Scan QR Code</h4>
                  <div id="divQRCode" style="padding-top: 20px;"></div>
                <br />
                <button type="button" class="btn btn-primary" onclick="downloadQRCode()"><i class="glyphicon glyphicon-download"></i> Download QR Code</button>
            </div>
        </div>
    </div>
        <div class="row">
            <!-- Generate div divQRCode to show QR Code image-->
          
        </div>
    </div>
</asp:Content>
