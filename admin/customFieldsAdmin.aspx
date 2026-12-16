<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="customFieldsAdmin.aspx.cs" Inherits="admin_customFieldsAdmin" %>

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
        }
        .page-card-header h3 {
            margin: 0;
            color: #222;
            font-weight: 700;
        }
        .add-field-form {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
            margin-bottom: 25px;
            padding: 18px;
            background-color: #fafafa;
            border-radius: 10px;
        }
        .add-field-form input[type="text"],
        .add-field-form select {
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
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
        }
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
        .btn-edit, .btn-delete, .btn-update, .btn-cancel, .btn-restore, .btn-hard-delete {
            display: inline-block;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none !important;
            margin: 2px;
            border: 1px solid transparent;
            cursor: pointer;
        }
        .btn-edit { background-color: #D4AF37; color: #222; }
        .btn-edit:hover { background-color: #222; color: #D4AF37; }
        .btn-delete { background-color: #fff; color: #d9534f; border-color: #d9534f; }
        .btn-delete:hover { background-color: #d9534f; color: #fff; }
        .btn-restore { background-color: #fff; color: #28a745; border-color: #28a745; }
        .btn-restore:hover { background-color: #28a745; color: #fff; }
        .btn-hard-delete { background-color: #d9534f; color: #fff; }
        .btn-hard-delete:hover { background-color: #a83a30; color: #fff; }
        .btn-update { background-color: #222; color: #D4AF37; }
        .btn-update:hover { background-color: #D4AF37; color: #222; }
        .btn-cancel { background-color: #f0f0f0; color: #555; }
        .btn-cancel:hover { background-color: #ddd; }
        .status-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-active { background-color: #e6f7ec; color: #28a745; }
        .status-inactive { background-color: #fdecea; color: #d9534f; }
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
    <script type="text/javascript">
        function confirmHardDelete() {
            return confirm("این فیلد و تمام جواب‌هایی که کاربران قبلاً برایش ثبت کرده‌اند برای همیشه حذف می‌شود.\nاین عملیات قابل بازگشت نیست. آیا مطمئن هستید؟");
        }
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>مدیریت فیلدهای دلخواه پروفایل</h3>
            </div>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="add-field-form">
                <asp:TextBox ID="TextBoxNewLabel" runat="server" placeholder="عنوان فیلد جدید (مثلاً: کد پستی)"></asp:TextBox>
                <asp:DropDownList ID="DropDownListNewType" runat="server">
                    <asp:ListItem Text="تک‌خطی" Value="text"></asp:ListItem>
                    <asp:ListItem Text="چندخطی" Value="textarea"></asp:ListItem>
                </asp:DropDownList>
                <label style="font-size:13px;">
                    <asp:CheckBox ID="CheckBoxNewRequired" runat="server" /> اجباری باشد
                </label>
                <asp:Button ID="ButtonAddField" runat="server" CssClass="btn btn-add-row" Text="+ افزودن فیلد" OnClick="ButtonAddField_Click" />
            </div>

            <asp:SqlDataSource ID="SqlDataSourceFields" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT * FROM ProfileCustomFields ORDER BY DisplayOrder, FieldId"
                UpdateCommand="UPDATE ProfileCustomFields SET FieldLabel=@FieldLabel, FieldType=@FieldType, IsRequired=@IsRequired, DisplayOrder=@DisplayOrder WHERE FieldId=@FieldId">
                <UpdateParameters>
                    <asp:Parameter Name="FieldLabel" Type="String" />
                    <asp:Parameter Name="FieldType" Type="String" />
                    <asp:Parameter Name="IsRequired" Type="Boolean" />
                    <asp:Parameter Name="DisplayOrder" Type="Int32" />
                    <asp:Parameter Name="FieldId" Type="Int32" />
                </UpdateParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewFields" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="FieldId"
                    DataSourceID="SqlDataSourceFields"
                    AlternateRowStyle-CssClass="alt-row"
                    GridLines="None"
                    OnRowCommand="GridViewFields_RowCommand">
                    <Columns>
                        <asp:TemplateField ShowHeader="False">
                            <EditItemTemplate>
                                <asp:LinkButton ID="LinkButton1" runat="server" CssClass="btn-update" CausesValidation="True" CommandName="Update" Text="Update"></asp:LinkButton>
                                <asp:LinkButton ID="LinkButton2" runat="server" CssClass="btn-cancel" CausesValidation="False" CommandName="Cancel" Text="Cancel"></asp:LinkButton>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:LinkButton ID="LinkButton1" runat="server" CssClass="btn-edit" CausesValidation="False" CommandName="Edit" Text="Edit"></asp:LinkButton>
                                <asp:LinkButton ID="LinkButtonToggle" runat="server" CssClass='<%# (bool)Eval("IsActive") ? "btn-delete" : "btn-restore" %>'
                                    CausesValidation="False" CommandName="ToggleActive"
                                    CommandArgument='<%# Eval("FieldId") %>'
                                    Text='<%# (bool)Eval("IsActive") ? "غیرفعال کردن" : "فعال کردن" %>'></asp:LinkButton>
                                <br />
                                <asp:LinkButton ID="LinkButtonHardDelete" runat="server" CssClass="btn-hard-delete"
                                    CausesValidation="False" CommandName="HardDelete"
                                    CommandArgument='<%# Eval("FieldId") %>'
                                    OnClientClick="return confirmHardDelete();"
                                    Text="حذف کامل و همیشگی"></asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="FieldId" HeaderText="شناسه" ReadOnly="True" />
                        <asp:BoundField DataField="FieldLabel" HeaderText="عنوان فیلد" />
                        <asp:TemplateField HeaderText="نوع">
                            <ItemTemplate><%# Eval("FieldType").ToString() == "textarea" ? "چندخطی" : "تک‌خطی" %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:DropDownList ID="DropDownListEditType" runat="server">
                                    <asp:ListItem Text="تک‌خطی" Value="text"></asp:ListItem>
                                    <asp:ListItem Text="چندخطی" Value="textarea"></asp:ListItem>
                                </asp:DropDownList>
                            </EditItemTemplate>
                        </asp:TemplateField>
                        <asp:CheckBoxField DataField="IsRequired" HeaderText="اجباری" />
                        <asp:BoundField DataField="DisplayOrder" HeaderText="ترتیب نمایش" />

                        <asp:TemplateField HeaderText="وضعیت">
                            <ItemTemplate>
                                <span class='<%# (bool)Eval("IsActive") ? "status-badge status-active" : "status-badge status-inactive" %>'>
                                    <%# (bool)Eval("IsActive") ? "فعال" : "غیرفعال" %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>