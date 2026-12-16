<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="productImagesAdmin.aspx.cs" Inherits="admin_productImagesAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
        }
        .page-card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .page-card-header h3 {
            margin: 0;
            color: #222;
            font-weight: 700;
        }
        .back-link-admin {
            color: #555;
            font-size: 13px;
            text-decoration: none;
            font-weight: 600;
        }
        .back-link-admin:hover { color: #D4AF37; }

        .add-images-form {
            background-color: #fafafa;
            border-radius: 10px;
            padding: 18px;
            margin-bottom: 25px;
            border: 1px solid #f0f0f0;
        }
        .add-images-form label {
            font-weight: 600;
            font-size: 13px;
            color: #555;
            margin-left: 6px;
            display: block;
            margin-bottom: 6px;
        }
        .btn-add-row {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 8px 22px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
        }
        .btn-add-row:hover {
            background-color: #222 !important;
            color: #D4AF37 !important;
        }
        .msg-box {
            display: block;
            padding: 10px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 15px;
        }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }

        .gallery-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 18px;
        }
        .gallery-item-card {
            width: 180px;
            border: 1px solid #eee;
            border-radius: 10px;
            overflow: hidden;
            text-align: center;
            background: #fafafa;
            position: relative;
        }
        .gallery-item-card.is-main {
            border-color: #D4AF37;
            border-width: 2px;
            background: #fffdf3;
        }
        .main-badge {
            position: absolute;
            top: 8px;
            right: 8px;
            background-color: #D4AF37;
            color: #222;
            font-size: 11px;
            font-weight: 700;
            padding: 2px 10px;
            border-radius: 10px;
        }
        .gallery-item-card img {
            width: 100%;
            height: 150px;
            object-fit: contain;
            background: #fff;
            padding: 8px;
            box-sizing: border-box;
        }
        .gallery-item-actions {
            padding: 10px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .btn-set-main, .btn-delete-img {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none !important;
            cursor: pointer;
            border: 1px solid transparent;
        }
        .btn-set-main { background-color: #222; color: #D4AF37; }
        .btn-set-main[disabled] { background-color: #eee !important; color: #aaa !important; cursor: default; }
        .btn-delete-img { background-color: #fff; color: #d9534f; border-color: #d9534f; }
        .btn-delete-img:hover { background-color: #d9534f; color: #fff; }

        .empty-gallery-msg {
            color: #888;
            font-size: 13px;
            padding: 15px 0;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>گالری تصاویر محصول: <asp:Literal ID="LiteralProductName" runat="server"></asp:Literal></h3>
                <a class="back-link-admin" href="mahsoolat.aspx">← بازگشت به لیست محصولات</a>
            </div>

            <asp:Label ID="LabelMsg" runat="server" Visible="false"></asp:Label>

            <div class="add-images-form">
                <label>افزودن تصویر (می‌تونی چند تا رو با هم انتخاب کنی)</label>
                <asp:FileUpload ID="FileUploadImages" runat="server" AllowMultiple="true" CssClass="form-control" />
                <br />
                <asp:Button ID="ButtonUpload" runat="server" CssClass="btn btn-add-row" Text="+ افزودن به گالری" OnClick="ButtonUpload_Click" Style="margin-top: 12px;" />
            </div>

            <asp:Repeater ID="RepeaterGallery" runat="server" OnItemCommand="RepeaterGallery_ItemCommand">
                <HeaderTemplate>
                    <div class="gallery-grid">
                </HeaderTemplate>
                <ItemTemplate>
                    <div class='<%# (bool)Eval("IsMain") ? "gallery-item-card is-main" : "gallery-item-card" %>'>
                        <asp:Panel runat="server" CssClass="main-badge" Visible='<%# (bool)Eval("IsMain") %>'>عکس اصلی</asp:Panel>
                        <img src='<%# ResolveUrl("~/images/products/" + Eval("ImageFileName")) %>' alt="" />
                        <div class="gallery-item-actions">
                            <asp:LinkButton ID="LinkButtonSetMain" runat="server" CssClass="btn-set-main"
                                CommandName="SetMain" CommandArgument='<%# Eval("ImageId") %>'
                                Enabled='<%# !(bool)Eval("IsMain") %>'
                                Text='<%# (bool)Eval("IsMain") ? "عکس اصلی" : "تعیین به عنوان اصلی" %>'></asp:LinkButton>
                            <asp:LinkButton ID="LinkButtonDelete" runat="server" CssClass="btn-delete-img"
                                CommandName="DeleteImage" CommandArgument='<%# Eval("ImageId") %>'
                                OnClientClick="return confirm('این عکس حذف شود؟');"
                                Text="حذف"></asp:LinkButton>
                        </div>
                    </div>
                </ItemTemplate>
                <FooterTemplate>
                    </div>
                </FooterTemplate>
            </asp:Repeater>

            <asp:Label ID="LabelEmptyGallery" runat="server" CssClass="empty-gallery-msg" Text="هنوز عکسی برای این محصول اضافه نشده." Visible="false"></asp:Label>
        </div>
    </div>
</asp:Content>
