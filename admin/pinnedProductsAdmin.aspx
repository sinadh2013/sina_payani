<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="pinnedProductsAdmin.aspx.cs" Inherits="admin_pinnedProductsAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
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
            flex-wrap: wrap;
            gap: 12px;
        }
        .page-card-header h3 {
            margin: 0;
            color: #222;
            font-weight: 700;
        }
        .pin-counter {
            display: inline-block;
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 700;
            background-color: #fff8dc;
            color: #7a6100;
            border: 1px solid #ffe58a;
        }
        .pin-counter.full {
            background-color: #fdecea;
            color: #d9534f;
            border-color: #f5c6cb;
        }
        .search-box {
            display: flex;
            gap: 8px;
            margin-bottom: 20px;
        }
        .search-box input[type="text"] {
            flex: 1;
            padding: 8px 14px;
            border: 1px solid #ddd;
            border-radius: 20px;
        }
        .btn-search {
            background-color: #222 !important;
            color: #D4AF37 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 8px 22px !important;
            border-radius: 20px !important;
        }
        .btn-search:hover { background-color: #D4AF37 !important; color: #222 !important; }

        .table-responsive {
            border-radius: 10px;
            overflow-x: auto;
            border: 1px solid #f0f0f0;
        }
        .grid-cool {
            margin-bottom: 0;
            white-space: nowrap;
        }
        .grid-cool th {
            background-color: #222 !important;
            color: #D4AF37 !important;
            font-weight: 600 !important;
            border: none !important;
            padding: 14px 15px !important;
        }
        .grid-cool td {
            padding: 12px 15px !important;
            vertical-align: middle !important;
            border-color: #f5f5f5 !important;
        }
        .grid-cool tbody tr:hover {
            background-color: #fffbea !important;
        }
        .grid-cool .alt-row { background-color: #fafafa; }
        .product-thumb {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #eee;
        }
        .btn-pin, .btn-unpin {
            display: inline-block;
            padding: 5px 16px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            border: none;
            cursor: pointer;
        }
        .btn-pin { background-color: #D4AF37; color: #222; }
        .btn-pin:hover { background-color: #222; color: #D4AF37; }
        .btn-unpin { background-color: #fff; color: #d9534f; border: 1px solid #d9534f; }
        .btn-unpin:hover { background-color: #d9534f; color: #fff; }
        .status-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-pinned { background-color: #fff8dc; color: #a67c00; }
        .msg-box {
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 15px;
        }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>محصولات پین‌شده (از دستشون نده)</h3>
                <asp:Label ID="LabelCounter" runat="server" CssClass="pin-counter"></asp:Label>
            </div>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="search-box">
                <asp:TextBox ID="TextBoxSearch" runat="server" placeholder="جستجو با نام محصول..."></asp:TextBox>
                <asp:Button ID="ButtonSearch" runat="server" CssClass="btn btn-search" Text="جستجو" OnClick="ButtonSearch_Click" />
            </div>

            <asp:SqlDataSource ID="SqlDataSourceProducts" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT m.id, m.kalaName, m.kalaFee, m.kalaPik, m.IsFeatured, b.barndName
                               FROM mahsoolat m
                               INNER JOIN brands b ON m.brandID = b.id
                               WHERE m.tikActive = 1 AND (@Search = '' OR m.kalaName LIKE '%' + @Search + '%')
                               ORDER BY m.IsFeatured DESC, m.kalaName">
                <SelectParameters>
                    <asp:ControlParameter Name="Search" ControlID="TextBoxSearch" PropertyName="Text" Type="String" DefaultValue="" />
                </SelectParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewProducts" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="id"
                    DataSourceID="SqlDataSourceProducts"
                    AlternateRowStyle-CssClass="alt-row"
                    AllowPaging="True"
                    GridLines="None"
                    OnRowCommand="GridViewProducts_RowCommand">
                    <Columns>
                        <asp:TemplateField HeaderText="تصویر">
                            <ItemTemplate>
                                <asp:Image ID="Image1" runat="server" CssClass="product-thumb"
                                    ImageUrl='<%# "~/images/products/" + Eval("kalaPik") %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="kalaName" HeaderText="نام محصول" />
                        <asp:BoundField DataField="barndName" HeaderText="برند" />
                        <asp:BoundField DataField="kalaFee" HeaderText="قیمت" DataFormatString="{0:N0}" />

                        <asp:TemplateField HeaderText="وضعیت">
                            <ItemTemplate>
                                <asp:Panel runat="server" CssClass="status-badge status-pinned" Visible='<%# (bool)Eval("IsFeatured") %>'>پین‌شده</asp:Panel>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="عملیات">
                            <ItemTemplate>
                                <asp:LinkButton ID="LinkButtonTogglePin" runat="server"
                                    CssClass='<%# (bool)Eval("IsFeatured") ? "btn-unpin" : "btn-pin" %>'
                                    CommandName="TogglePin"
                                    CommandArgument='<%# Eval("id") %>'
                                    Text='<%# (bool)Eval("IsFeatured") ? "حذف از پین" : "+ پین کردن" %>'>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>