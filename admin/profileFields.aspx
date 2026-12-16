<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="profileFields.aspx.cs" Inherits="admin_profileFields" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
        }
        .page-card h3 {
            margin: 0 0 20px 0;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .field-form-row {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
            margin-bottom: 15px;
        }
        .field-form-row .form-control {
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 6px !important;
        }
        .btn-add-field {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 25px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
        }
        .btn-add-field:hover {
            background-color: #222 !important;
            color: #D4AF37 !important;
        }
        .alert-style {
            display: block;
            margin-bottom: 15px;
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            background-color: #fff8dc;
            color: #7a6100;
            border: 1px solid #ffe58a;
        }
        .table-responsive {
            border-radius: 10px;
            overflow: hidden;
            border: 1px solid #f0f0f0;
        }
        .grid-cool th {
            background-color: #222 !important;
            color: #D4AF37 !important;
            font-weight: 600 !important;
            border: none !important;
            padding: 14px 15px !important;
            text-transform: uppercase;
            font-size: 12px;
        }
        .grid-cool td {
            padding: 12px 15px !important;
            vertical-align: middle !important;
        }
        .btn-edit, .btn-delete, .btn-update, .btn-cancel {
            display: inline-block;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            margin: 2px;
        }
        .btn-edit { background-color: #D4AF37; color: #222; }
        .btn-delete { background-color: #fff; color: #d9534f; border: 1px solid #d9534f; }
        .btn-update { background-color: #222; color: #D4AF37; }
        .btn-cancel { background-color: #f0f0f0; color: #555; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>مدیریت فیلدهای دلخواه پروفایل کاربر</h3>

            <asp:Label ID="Label_Alert" runat="server" CssClass="alert-style" Visible="false"></asp:Label>

            <div class="field-form-row">
                <asp:TextBox ID="TextBox_Label" runat="server" CssClass="form-control" placeholder="عنوان فیلد (مثلاً: کد پستی)"></asp:TextBox>
                <asp:DropDownList ID="DropDownList_Type" runat="server" CssClass="form-control">
                    <asp:ListItem Text="متن کوتاه" Value="text" />
                    <asp:ListItem Text="متن بلند" Value="textarea" />
                </asp:DropDownList>
                <label style="font-size:13px;">
                    <asp:CheckBox ID="CheckBox_Required" runat="server" /> اجباری باشد
                </label>
                <asp:TextBox ID="TextBox_Order" runat="server" CssClass="form-control" placeholder="ترتیب نمایش" Style="width:100px;"></asp:TextBox>
                <asp:Button ID="Button1" runat="server" CssClass="btn btn-add-field" Text="+ افزودن فیلد" OnClick="Button1_Click" />
            </div>

            <asp:SqlDataSource ID="SqlDataSource1" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT * FROM [ProfileCustomFields] ORDER BY [DisplayOrder]"
                DeleteCommand="DELETE FROM [ProfileCustomFields] WHERE [FieldId] = @FieldId"
                InsertCommand="INSERT INTO [ProfileCustomFields] ([FieldLabel], [FieldType], [IsRequired], [DisplayOrder], [IsActive]) VALUES (@FieldLabel, @FieldType, @IsRequired, @DisplayOrder, @IsActive)"
                UpdateCommand="UPDATE [ProfileCustomFields] SET [FieldLabel] = @FieldLabel, [FieldType] = @FieldType, [IsRequired] = @IsRequired, [DisplayOrder] = @DisplayOrder, [IsActive] = @IsActive WHERE [FieldId] = @FieldId">
                <DeleteParameters>
                    <asp:Parameter Name="FieldId" Type="Int32" />
                </DeleteParameters>
                <InsertParameters>
                    <asp:Parameter Name="FieldLabel" Type="String" />
                    <asp:Parameter Name="FieldType" Type="String" />
                    <asp:Parameter Name="IsRequired" Type="Boolean" />
                    <asp:Parameter Name="DisplayOrder" Type="Int32" />
                    <asp:Parameter Name="IsActive" Type="Boolean" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="FieldLabel" Type="String" />
                    <asp:Parameter Name="FieldType" Type="String" />
                    <asp:Parameter Name="IsRequired" Type="Boolean" />
                    <asp:Parameter Name="DisplayOrder" Type="Int32" />
                    <asp:Parameter Name="IsActive" Type="Boolean" />
                    <asp:Parameter Name="FieldId" Type="Int32" />
                </UpdateParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridView1" runat="server" CssClass="table table-hover grid-cool" GridLines="None"
                    AutoGenerateColumns="False" DataKeyNames="FieldId" DataSourceID="SqlDataSource1">
                    <Columns>
                        <asp:TemplateField ShowHeader="False">
                            <EditItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn-update" CommandName="Update" Text="ذخیره"></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-cancel" CausesValidation="False" CommandName="Cancel" Text="انصراف"></asp:LinkButton>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn-edit" CausesValidation="False" CommandName="Edit" Text="ویرایش"></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-delete" CausesValidation="False" CommandName="Delete" Text="حذف"></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="FieldId" HeaderText="ID" ReadOnly="True" InsertVisible="False" />
                        <asp:BoundField DataField="FieldLabel" HeaderText="عنوان فیلد" />
                        <asp:BoundField DataField="FieldType" HeaderText="نوع" />
                        <asp:CheckBoxField DataField="IsRequired" HeaderText="اجباری؟" />
                        <asp:BoundField DataField="DisplayOrder" HeaderText="ترتیب" />
                        <asp:CheckBoxField DataField="IsActive" HeaderText="فعال؟" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>