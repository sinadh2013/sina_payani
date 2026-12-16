<%--شروع ای اس پی ایکس محصولات--%>

<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="mahsoolat.aspx.cs" Inherits="admin_mahsoolat" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .product-thumb {
            width: 60px;
            height: 60px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #eee;
        }

        .btn-manage-images {
            display: inline-block;
            margin-top: 6px;
            background-color: #D4AF37;
            color: #222;
            border: none;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 11.5px;
            font-weight: 700;
            text-decoration: none !important;
        }
        .btn-manage-images:hover {
            background-color: #222;
            color: #D4AF37;
        }

        .file-upload-style {
            display: block;
            margin-bottom: 5px;
            font-size: 12px;
        }

        .current-img-text {
            font-size: 11px;
            color: #888;
        }

        .linked-source-badge {
            display: inline-block;
            background-color: #fff8dc;
            color: #a67c00;
            border: 1px solid #ffe58a;
            padding: 3px 10px;
            border-radius: 14px;
            font-size: 11px;
            font-weight: 600;
        }

        .price-source-select {
            padding: 6px 8px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 12.5px;
            max-width: 180px;
        }

        .form-help-inline {
            display: block;
            font-size: 10.5px;
            color: #999;
            margin-top: 4px;
            max-width: 180px;
            white-space: normal;
        }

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

        .btn-add-row {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 8px 22px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
            transition: all 0.25s ease !important;
        }

            .btn-add-row:hover {
                background-color: #222 !important;
                color: #D4AF37 !important;
                transform: translateY(-2px);
            }

        /* اصلاح‌شده: overflow-x به‌جای overflow، تا اسکرول افقی واقعی داشته باشیم */
        .table-responsive {
            border-radius: 10px;
            overflow-x: auto;
            overflow-y: hidden;
            border: 1px solid #f0f0f0;
            -webkit-overflow-scrolling: touch;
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
                text-transform: uppercase;
                font-size: 12px;
                letter-spacing: 0.5px;
            }

            .grid-cool td {
                padding: 12px 15px !important;
                vertical-align: middle !important;
                border-color: #f5f5f5 !important;
            }

            .grid-cool tr {
                transition: background-color 0.2s ease;
            }

            .grid-cool tbody tr:hover {
                background-color: #fffbea !important;
            }

            .grid-cool .alt-row {
                background-color: #fafafa;
            }

            .grid-cool input[type="checkbox"] {
                transform: scale(1.3);
                accent-color: #D4AF37;
            }

        .btn-edit, .btn-delete, .btn-update, .btn-cancel {
            display: inline-block;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none !important;
            margin: 2px;
            transition: all 0.2s;
            border: 1px solid transparent;
            cursor: pointer;
        }

        .btn-edit {
            background-color: #D4AF37;
            color: #222;
        }

            .btn-edit:hover {
                background-color: #222;
                color: #D4AF37;
            }

        .btn-delete {
            background-color: #fff;
            color: #d9534f;
            border-color: #d9534f;
        }

            .btn-delete:hover {
                background-color: #d9534f;
                color: #fff;
            }

        .btn-update {
            background-color: #222;
            color: #D4AF37;
        }

            .btn-update:hover {
                background-color: #D4AF37;
                color: #222;
            }

        .btn-cancel {
            background-color: #f0f0f0;
            color: #555;
        }

            .btn-cancel:hover {
                background-color: #ddd;
            }

        .grid-cool .pagination-row {
            background-color: #fafafa !important;
        }

            .grid-cool .pagination-row a,
            .grid-cool .pagination-row span {
                color: #222 !important;
                font-weight: 600;
                padding: 4px 10px;
            }
    </style>
</asp:Content>

<asp:Content ID="Content2" runat="server" ContentPlaceHolderID="ContentPlaceHolder1">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>محصولات این برند</h3>
                <asp:Button ID="Button1" CssClass="btn btn-add-row" runat="server" Text="+ افزودن ردیف" OnClick="Button1_Click" />
            </div>

            <asp:SqlDataSource ID="SqlDataSource1" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT * FROM [mahsoolat] WHERE [brandID] = @brandID"
                DeleteCommand="DELETE FROM [mahsoolat] WHERE [id] = @id"
                UpdateCommand="UPDATE [mahsoolat] SET [kalaName] = @kalaName, [kalaFee] = @kalaFee, [kalaPik] = @kalaPik, [tikActive] = @tikActive, [tikTakhfif] = @tikTakhfif, [takhfifFee] = @takhfifFee, [kalaMojoodi] = @kalaMojoodi, [updator] = @updator, [updateTime_miladi] = @updateTime_miladi, [updateTime_shamsi] = @updateTime_shamsi, [kalatozih] = @kalatozih, [PriceRefSourceId] = @PriceRefSourceId, [PriceRefBaseValue] = @PriceRefBaseValue, [PriceRefBasePrice] = @PriceRefBasePrice WHERE [id] = @id"
                InsertCommand="INSERT INTO [mahsoolat] ([kalaName], [kalaFee], [kalaPik], [brandID], [tikActive], [tikTakhfif], [takhfifFee], [kalaMojoodi], [updator], [updateTime_miladi], [updateTime_shamsi], [kalatozih]) VALUES (@kalaName, @kalaFee, @kalaPik, @brandID, @tikActive, @tikTakhfif, @takhfifFee, @kalaMojoodi, @updator, @updateTime_miladi, @updateTime_shamsi, @kalatozih)">
                <SelectParameters>
                    <asp:QueryStringParameter Name="brandID" QueryStringField="brandId" Type="Int32" />
                </SelectParameters>
                <DeleteParameters>
                    <asp:Parameter Name="id" Type="Int32" />
                </DeleteParameters>
                <UpdateParameters>
                    <asp:Parameter Name="kalaName" Type="String" />
                    <asp:Parameter Name="kalaFee" Type="Decimal" />
                    <asp:Parameter Name="kalaPik" Type="String" />
                    <asp:Parameter Name="tikActive" Type="Boolean" />
                    <asp:Parameter Name="tikTakhfif" Type="Boolean" />
                    <asp:Parameter Name="takhfifFee" Type="Decimal" />
                    <asp:Parameter Name="kalaMojoodi" Type="Int32" />
                    <asp:Parameter Name="updator" Type="String" />
                    <asp:Parameter Name="updateTime_miladi" Type="DateTime" />
                    <asp:Parameter Name="updateTime_shamsi" Type="String" />
                    <asp:Parameter Name="kalatozih" Type="String" />
                    <asp:Parameter Name="PriceRefSourceId" Type="Int32" />
                    <asp:Parameter Name="PriceRefBaseValue" Type="Decimal" />
                    <asp:Parameter Name="PriceRefBasePrice" Type="Decimal" />
                    <asp:Parameter Name="id" Type="Int32" />
                </UpdateParameters>
                <InsertParameters>
                    <asp:Parameter Name="kalaName" Type="String" />
                    <asp:Parameter Name="kalaFee" Type="Decimal" />
                    <asp:Parameter Name="kalaPik" Type="String" />
                    <asp:Parameter Name="brandID" Type="Int32" />
                    <asp:Parameter Name="tikActive" Type="Boolean" />
                    <asp:Parameter Name="tikTakhfif" Type="Boolean" />
                    <asp:Parameter Name="takhfifFee" Type="Decimal" />
                    <asp:Parameter Name="kalaMojoodi" Type="Int32" />
                    <asp:Parameter Name="updator" Type="String" />
                    <asp:Parameter Name="updateTime_miladi" Type="DateTime" />
                    <asp:Parameter Name="updateTime_shamsi" Type="String" />
                    <asp:Parameter Name="kalatozih" Type="String" />
                </InsertParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridView1" CssClass="table table-hover grid-cool" runat="server"
                    OnRowUpdating="GridView1_RowUpdating"
                    AllowSorting="True" AutoGenerateColumns="False" DataKeyNames="id"
                    DataSourceID="SqlDataSource1"
                    AlternateRowStyle-CssClass="alt-row"
                    PagerStyle-CssClass="pagination-row"
                    AllowPaging="True"
                    GridLines="None" OnRowDataBound="GridView1_RowDataBound">
                    <Columns>
                        <asp:TemplateField ShowHeader="False">
                            <EditItemTemplate>
                                <asp:LinkButton ID="LinkButton1" runat="server" CssClass="btn-update" CausesValidation="True" CommandName="Update" Text="Update"></asp:LinkButton>
                                <asp:LinkButton ID="LinkButton2" runat="server" CssClass="btn-cancel" CausesValidation="False" CommandName="Cancel" Text="Cancel"></asp:LinkButton>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:LinkButton ID="LinkButton1" runat="server" CssClass="btn-edit" CausesValidation="False" CommandName="Edit" Text="Edit"></asp:LinkButton>
                                <asp:LinkButton ID="LinkButton2" runat="server" CssClass="btn-delete" CausesValidation="False" CommandName="Delete" Text="Delete"></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="id" HeaderText="id" InsertVisible="False" ReadOnly="True" SortExpression="id" />
                        <asp:BoundField DataField="kalaName" HeaderText="نام کالا" SortExpression="kalaName" />
                        <asp:BoundField DataField="kalaFee" HeaderText="قیمت" SortExpression="kalaFee" />

                        <asp:TemplateField HeaderText="وابسته به قیمت">
                            <ItemTemplate>
                                <asp:Label ID="LabelLinkedSource" runat="server" CssClass="linked-source-badge"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="DropDownPriceSource" runat="server" CssClass="price-source-select">
                                    <asp:ListItem Text="— هیچ‌کدام (قیمت دستی) —" Value="0" />
                                </asp:DropDownList>
                                <span class="form-help-inline">اگه انتخاب کنی، با ذخیره‌ی این ردیف، قیمت الان به‌عنوان مبنا ثبت می‌شه و از این به بعد با تغییر اون منبع، خودکار تغییر می‌کنه.</span>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="تصویر محصول" SortExpression="kalaPik">
                            <ItemTemplate>
                                <asp:Image ID="Image1" runat="server"
                                    ImageUrl='<%# "~/images/products/" + Eval("kalaPik") %>'
                                    CssClass="product-thumb" />
                                <br />
                                <asp:HyperLink runat="server" CssClass="btn-manage-images"
                                    NavigateUrl='<%# "~/admin/productImagesAdmin.aspx?productId=" + Eval("id") %>'
                                    Text="مدیریت گالری تصاویر"></asp:HyperLink>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:FileUpload ID="FileUpload1" runat="server" CssClass="file-upload-style" />
                                <asp:Label ID="Label_CurrentImg" runat="server" CssClass="current-img-text" Text='<%# Eval("kalaPik") %>'></asp:Label>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="brandID" HeaderText="brandID" SortExpression="brandID" ReadOnly="True" />
                        <asp:CheckBoxField DataField="tikActive" HeaderText="فعال" SortExpression="tikActive" />
                        <asp:CheckBoxField DataField="tikTakhfif" HeaderText="تخفیف دارد" SortExpression="tikTakhfif" />
                        <asp:BoundField DataField="takhfifFee" HeaderText="درصد تخفیف" SortExpression="takhfifFee" />
                        <asp:BoundField DataField="kalaMojoodi" HeaderText="موجودی" SortExpression="kalaMojoodi" />

                        <asp:TemplateField HeaderText="updator" SortExpression="updator">
                            <EditItemTemplate>
                                <asp:TextBox ID="TextBox_updator" runat="server" Text='<%# Bind("updator") %>'></asp:TextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="Label1" runat="server" Text='<%# Bind("updator") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="updateTime_miladi" SortExpression="updateTime_miladi">
                            <EditItemTemplate>
                                <asp:TextBox ID="TextBox_updateTime_miladi" runat="server" Text='<%# Bind("updateTime_miladi") %>'></asp:TextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="Label2" runat="server" Text='<%# Bind("updateTime_miladi") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="updateTime_shamsi" SortExpression="updateTime_shamsi">
                            <EditItemTemplate>
                                <asp:TextBox ID="TextBox_updateTime_shamsi" runat="server" Text='<%# Bind("updateTime_shamsi") %>'></asp:TextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="Label3" runat="server" Text='<%# Bind("updateTime_shamsi") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="kalatozih" HeaderText="توضیحات" SortExpression="kalatozih" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
<%--پایان ای اس پی ایکس محصولات--%>