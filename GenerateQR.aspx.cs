using QRCoder;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Drawing;
using System.Drawing.Imaging;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace AlankarNewDesign
{
    public partial class GenerateQR : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }
        // Generate QR Code Web method to Generate QR Code
        [System.Web.Services.WebMethod]
        public static string GenerateQRCode(string qrCodeData)
        {
            // Generate QR Code
            QRCodeGenerator qrGenerator = new QRCodeGenerator();
            QRCodeData qrCodeDataObj = qrGenerator.CreateQrCode(qrCodeData, QRCodeGenerator.ECCLevel.Q);
            QRCode qrCode = new QRCode(qrCodeDataObj);
            Bitmap qrCodeImage = qrCode.GetGraphic(20);
            // Save QR Code Image
            string uniqueFileName = DateTime.Now.ToString("yyyyMMddHHmmss");
            string filePath = HttpContext.Current.Server.MapPath("~/QRCodeImages/") + uniqueFileName + ".png";
            qrCodeImage.Save(filePath, ImageFormat.Png);
            string ImgPath = "/QRCodeImages/" + uniqueFileName + ".png";
            return ImgPath;
        }

        [System.Web.Services.WebMethod]
        public static bool ValidateInvoiceNo(string invoiceNo)
        {
            DbConnection generic = new DbConnection();
            bool isInvoiceNoExists = generic._checkIsExists("SELECT * FROM GST_INV WHERE inv_no = '"+ invoiceNo +"'");
            return isInvoiceNoExists;
        }

        [WebMethod]
        public static string GetInvoiceDetails(string invNo)
        {
            
            string connectionString = ConfigurationManager.ConnectionStrings["D__DEVELOPMENT_SOFTWARE_UPDATED_DB_ALANKAR_DB_MDFConnectionString"].ConnectionString; // 🔹 तुमचा SQL Server कनेक्शन स्ट्रिंग
            SqlDataReader reader;
            var result = new System.Collections.Generic.Dictionary<string, object>();

            
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                string query = "GET_INV_DETAILS_FOR_QR";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@INV_NO", invNo);
                    cmd.CommandType = System.Data.CommandType.StoredProcedure;
                    con.Open();
                    reader = cmd.ExecuteReader();

                    if (reader.Read()) // ✅ Data exists
                    {
                        result["success"] = true;
                        result["data"] = new
                        {
                            TMLPONumber = reader["PONO"],
                            POOrderItemNo = reader["PO_ORDER_ITEM_NO"],
                            PartQty = reader["INV_QTY"],
                            GSTInvoiceNo = reader["INV_NO"],
                            InvoiceDate = reader["INVOICE_DATE"],
                            GrossRate = reader["GROSS_RATE"],
                            NetRate = reader["NET_RATE"],
                            VendorCode = reader["VENDOR_CODE"],
                            InvoicePartNumber = reader["INV_PART_NO"],
                            TaxCGST = reader["CGST_VALUE"],
                            TaxSGST = reader["SGST_VALUE"],
                            TaxIGST = reader["IGST_VALUE"],
                            TaxUGST = reader["UGST_VALUE"],
                            TaxRateCGST = reader["CGST_RATE"],
                            TaxRateSGST = reader["SGST_RATE"],
                            TaxRateIGST = reader["IGST_RATE"],
                            TaxRateUGST = reader["UGST_RATE"],
                            Cess = reader["CESS"],
                            TotalValue = reader["TOTAL_INV_VALUE"],
                            HSNCode = reader["HSN/SAC"]
                        };
                    }
                    else // ❌ No Data
                    {
                        result["success"] = false;
                        result["message"] = "No data found.";
                    }
                    reader.Close();
                }
            }

            JavaScriptSerializer js = new JavaScriptSerializer();
            return js.Serialize(result); // ✅ Convert to JSON
        }
    }
}