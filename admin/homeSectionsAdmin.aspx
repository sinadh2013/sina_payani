<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="homeSectionsAdmin.aspx.cs" Inherits="admin_homeSectionsAdmin" %>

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
            margin: 0 0 20px;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .msg-box { padding: 10px 15px; border-radius: 8px; font-size: 13px; font-weight: 600; margin-bottom: 18px; }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }

        .add-section-form {
            background-color: #fafafa;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 30px;
            border: 2px solid transparent;
            transition: border-color 0.2s ease;
        }
        .add-section-form.editing-mode {
            border-color: #D4AF37;
            background-color: #fffdf3;
        }
        .add-section-form h4 {
            font-size: 15px;
            font-weight: 700;
            color: #222;
            margin: 0 0 16px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .editing-badge {
            background: #D4AF37;
            color: #222;
            font-size: 11px;
            padding: 3px 12px;
            border-radius: 12px;
            font-weight: 700;
        }
        .form-row { display: flex; flex-wrap: wrap; gap: 14px; margin-bottom: 14px; }
        .form-field { flex: 1; min-width: 200px; }
        .form-field label { display: block; font-size: 12.5px; font-weight: 600; color: #555; margin-bottom: 6px; }
        .form-field label .req-star { color: #d9534f; margin-right: 3px; }
        .form-field .form-help { font-size: 11px; color: #999; margin-top: 4px; display: block; }
        .form-field input[type="text"],
        .form-field input[type="number"],
        .form-field select,
        .form-field textarea {
            width: 100%;
            padding: 9px 12px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-family: inherit;
            font-size: 13.5px;
            box-sizing: border-box;
        }
        .form-field textarea { min-height: 90px; resize: vertical; }
        .banner-fields-box {
            border: 1px dashed #e0c04a;
            background-color: #fffdf0;
            border-radius: 10px;
            padding: 14px;
            width: 100%;
        }
        .btn-add-section {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 700 !important;
            padding: 10px 28px !important;
            border-radius: 25px !important;
        }
        .btn-add-section:hover { background-color: #222 !important; color: #D4AF37 !important; }
        .btn-cancel-edit {
            background: #f0f0f0 !important;
            color: #555 !important;
            border: none !important;
            font-weight: 700 !important;
            padding: 10px 24px !important;
            border-radius: 25px !important;
            margin-right: 8px;
        }

        .type-hint-box {
            font-size: 12px;
            color: #a67c00;
            background: #fff8dc;
            border: 1px solid #ffe58a;
            padding: 8px 14px;
            border-radius: 8px;
            margin-bottom: 14px;
        }

        .sections-list-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
        .sections-list-header h4 { font-size: 15px; font-weight: 700; color: #222; margin: 0; }
        .btn-save-order {
            background-color: #222 !important;
            color: #D4AF37 !important;
            border: none !important;
            font-weight: 700 !important;
            padding: 9px 24px !important;
            border-radius: 22px !important;
        }
        .btn-save-order:hover { background-color: #D4AF37 !important; color: #222 !important; }

        #sectionsListWrapper { border: 1px solid #f0f0f0; border-radius: 12px; overflow: hidden; }
        .section-drag-row {
            display: flex; align-items: center; gap: 14px; padding: 14px 16px;
            background-color: #fff; border-bottom: 1px solid #f2f2f2; transition: background-color 0.15s ease;
        }
        .section-drag-row:last-child { border-bottom: none; }
        .section-drag-row:hover { background-color: #fffbea; }
        .section-drag-row.dragging { opacity: 0.4; }
        .section-drag-row.drag-over-top { box-shadow: inset 0 3px 0 #D4AF37; }
        .section-drag-row.drag-over-bottom { box-shadow: inset 0 -3px 0 #D4AF37; }

        .drag-handle { cursor: grab; font-size: 20px; color: #bbb; user-select: none; padding: 4px 8px; flex-shrink: 0; }
        .drag-handle:active { cursor: grabbing; }

        .type-badge {
            display: inline-block; padding: 3px 12px; border-radius: 14px; font-size: 11px;
            font-weight: 700; background-color: #e8edf1; color: #3D5771; flex-shrink: 0; white-space: nowrap;
        }

        .section-row-info { flex: 1; min-width: 0; }
        .section-row-title { font-size: 14px; font-weight: 700; color: #222; margin-bottom: 2px; }
        .section-row-details { font-size: 12px; color: #888; }

        .section-row-actions { display: flex; align-items: center; gap: 8px; flex-shrink: 0; flex-wrap: wrap; }

        .btn-toggle-active { border: none; padding: 4px 14px; border-radius: 20px; font-size: 11.5px; font-weight: 700; cursor: pointer; }
        .btn-toggle-active.is-active { background-color: #e6f7ec; color: #28a745; }
        .btn-toggle-active.is-inactive { background-color: #f0f0f0; color: #999; }

        .btn-manage-images { background-color: #D4AF37; color: #222; border: none; padding: 4px 14px; border-radius: 20px; font-size: 11.5px; font-weight: 700; text-decoration: none !important; }
        .btn-manage-images:hover { background-color: #222; color: #D4AF37; }

        .btn-edit-section { background-color: #222; color: #D4AF37; border: none; padding: 4px 14px; border-radius: 20px; font-size: 11.5px; font-weight: 700; cursor: pointer; }
        .btn-edit-section:hover { background-color: #D4AF37; color: #222; }

        .btn-delete-section { background-color: #fff; color: #d9534f; border: 1px solid #d9534f; padding: 4px 14px; border-radius: 20px; font-size: 12px; font-weight: 600; cursor: pointer; }
        .btn-delete-section:hover { background-color: #d9534f; color: #fff; }
    </style>
    <script type="text/javascript">
        function toggleSectionFields() {
            var type = document.getElementById('<%= DropDownSectionType.ClientID %>').value;

            document.getElementById('fieldsProductRow').style.display = (type === 'ProductRow') ? 'flex' : 'none';
            document.getElementById('fieldLinkUrl').style.display = (type === 'ProductRow') ? 'block' : 'none';
            document.getElementById('fieldsBannerSize').style.display = (type === 'Banner') ? 'flex' : 'none';
            document.getElementById('fieldCustomHtml').style.display = (type === 'CustomHtml') ? 'block' : 'none';
            document.getElementById('fieldTextBlockBody').style.display = (type === 'TextBlock') ? 'block' : 'none';
        }

        // اعتبارسنجی قبل از ارسال - جلوی ارسال فرم رو می‌گیره اگه سایز بنر خالی مونده باشه
        function validateBeforeSubmit() {
            var type = document.getElementById('<%= DropDownSectionType.ClientID %>').value;
            if (type === 'Banner') {
                var w = document.getElementById('<%= TextBoxBannerWidth.ClientID %>').value.trim();
                var h = document.getElementById('<%= TextBoxBannerHeight.ClientID %>').value.trim();
                if (!w || !h || parseInt(w) <= 0 || parseInt(h) <= 0) {
                    alert('برای بخش «بنر»، حتماً باید عرض و ارتفاع (سایز) رو با عدد وارد کنی.');
                    return false;
                }
            }
            return true;
        }

        var draggedRow = null;

        function initDragList() {
            var rows = document.querySelectorAll('.section-drag-row');
            rows.forEach(function (row) {
                row.addEventListener('dragstart', function () {
                    draggedRow = row;
                    setTimeout(function () { row.classList.add('dragging'); }, 0);
                });
                row.addEventListener('dragend', function () {
                    row.classList.remove('dragging');
                    clearDragOverStyles();
                    updateOrderHiddenField();
                });
                row.addEventListener('dragover', function (e) {
                    e.preventDefault();
                    if (!draggedRow || draggedRow === row) return;
                    clearDragOverStyles();
                    var rect = row.getBoundingClientRect();
                    var isAfter = (e.clientY - rect.top) > (rect.height / 2);
                    row.classList.add(isAfter ? 'drag-over-bottom' : 'drag-over-top');
                });
                row.addEventListener('drop', function (e) {
                    e.preventDefault();
                    if (!draggedRow || draggedRow === row) return;
                    var rect = row.getBoundingClientRect();
                    var isAfter = (e.clientY - rect.top) > (rect.height / 2);
                    var wrapper = document.getElementById('sectionsListWrapper');
                    if (isAfter) { wrapper.insertBefore(draggedRow, row.nextSibling); }
                    else { wrapper.insertBefore(draggedRow, row); }
                    clearDragOverStyles();
                });
            });
        }

        function clearDragOverStyles() {
            document.querySelectorAll('.section-drag-row').forEach(function (r) {
                r.classList.remove('drag-over-top', 'drag-over-bottom');
            });
        }

        function updateOrderHiddenField() {
            var rows = document.querySelectorAll('.section-drag-row');
            var ids = [];
            rows.forEach(function (r) { ids.push(r.getAttribute('data-id')); });
            document.getElementById('<%= HiddenFieldOrder.ClientID %>').value = ids.join(',');
        }

        document.addEventListener('DOMContentLoaded', function () {
            initDragList();
            updateOrderHiddenField();
            toggleSectionFields();
        });
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>مدیریت کامل بخش‌های صفحه‌ی اصلی</h3>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="add-section-form" id="addSectionFormBox" runat="server">
                <h4>
                    <span id="formTitleText" runat="server">+ افزودن بخش جدید</span>
                    <asp:Label ID="LabelEditingBadge" runat="server" CssClass="editing-badge" Text="در حال ویرایش" Visible="false"></asp:Label>
                </h4>

                <div class="type-hint-box">
                    راهنما: «ردیف افقی محصولات» یه ردیف کارت مثل «پیشنهاد ویژه»ست. «ردیف برندها» دایره‌های برند رو نشون می‌ده. «بنر» یه یا چند عکس با سایز دلخواه خودته. «متن ساده» فقط یه تیتر و توضیح متنیه، بدون نیاز به کد.
                </div>

                <div class="form-row">
                    <div class="form-field">
                        <label>نوع/شکل بخش</label>
                        <asp:DropDownList ID="DropDownSectionType" runat="server" onchange="toggleSectionFields();" AutoPostBack="false">
                            <asp:ListItem Text="🖼 بنر (یک یا چند عکس، با سایز دلخواه)" Value="Banner" />
                            <asp:ListItem Text="🛒 ردیف افقی محصولات" Value="ProductRow" />
                            <asp:ListItem Text="🏷 ردیف دایره‌ای برندها" Value="BrandsRow" />
                            <asp:ListItem Text="📝 متن ساده (تیتر + توضیح)" Value="TextBlock" />
                            <asp:ListItem Text="⚙ بلوک سفارشی (HTML دلخواه - برای افراد حرفه‌ای)" Value="CustomHtml" />
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-field">
                        <label>عنوان بخش</label>
                        <asp:TextBox ID="TextBoxTitle" runat="server"></asp:TextBox>
                    </div>
                    <div class="form-field">
                        <label>آیکون (اموجی، اختیاری)</label>
                        <asp:TextBox ID="TextBoxIcon" runat="server" placeholder="🔥"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row" id="fieldsProductRow" runat="server">
                    <div class="form-field">
                        <label>منبع محصولات</label>
                        <asp:DropDownList ID="DropDownSourceFilter" runat="server">
                            <asp:ListItem Text="تخفیف‌دارها" Value="Discounted" />
                            <asp:ListItem Text="بیشترین تخفیف" Value="TopDiscount" />
                            <asp:ListItem Text="پرفروش‌ترین‌ها" Value="BestSellers" />
                            <asp:ListItem Text="منتخب ادمین (پین‌شده)" Value="Featured" />
                            <asp:ListItem Text="جدیدترین‌ها" Value="Newest" />
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="form-row" id="fieldLinkUrl" runat="server">
                    <div class="form-field">
                        <label>لینک «مشاهده همه» (اختیاری)</label>
                        <asp:TextBox ID="TextBoxLinkUrl" runat="server" placeholder="~/uzersSina/mahsoolatUser.aspx?discounted=1"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row" id="fieldsBannerSize" runat="server">
                    <div class="banner-fields-box">
                        <div class="form-row" style="margin-bottom:0;">
                            <div class="form-field">
                                <label><span class="req-star">*</span>عرض هر بنر (پیکسل)</label>
                                <asp:TextBox ID="TextBoxBannerWidth" runat="server" TextMode="Number" placeholder="مثلاً 1200"></asp:TextBox>
                            </div>
                            <div class="form-field">
                                <label><span class="req-star">*</span>ارتفاع هر بنر (پیکسل)</label>
                                <asp:TextBox ID="TextBoxBannerHeight" runat="server" TextMode="Number" placeholder="مثلاً 400"></asp:TextBox>
                            </div>
                            <div class="form-field">
                                <label>تعداد بنر در هر ردیف</label>
                                <asp:DropDownList ID="DropDownBannersPerRow" runat="server">
                                    <asp:ListItem Text="1 (اسلایدر متحرک)" Value="1" />
                                    <asp:ListItem Text="2 (کنار هم، ثابت)" Value="2" />
                                    <asp:ListItem Text="3 (کنار هم، ثابت)" Value="3" />
                                    <asp:ListItem Text="4 (کنار هم، ثابت)" Value="4" />
                                </asp:DropDownList>
                                <span class="form-help">اگه ۱ رو انتخاب کنی، بنرها مثل قبل به‌صورت اسلایدر می‌چرخن. اگه ۲ تا ۴ رو انتخاب کنی، اون‌تعداد بنر کنار هم و بدون چرخش نشون داده می‌شن (دقیقاً مثل نمونه‌هایی که فرستادی).</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="form-row" id="fieldTextBlockBody" runat="server">
                    <div class="form-field">
                        <label>متن توضیح</label>
                        <asp:TextBox ID="TextBoxTextBlockBody" runat="server" TextMode="MultiLine"></asp:TextBox>
                    </div>
                </div>

                <div class="form-row" id="fieldCustomHtml" runat="server">
                    <div class="form-field">
                        <label>محتوای HTML سفارشی</label>
                        <asp:TextBox ID="TextBoxCustomHtml" runat="server" TextMode="MultiLine" Style="direction:ltr; text-align:left;"></asp:TextBox>
                    </div>
                </div>

                <asp:HiddenField ID="HiddenFieldEditingId" runat="server" Value="0" />
                <asp:Button ID="ButtonAddSection" runat="server" CssClass="btn btn-add-section" Text="+ افزودن بخش" OnClick="ButtonAddSection_Click" OnClientClick="return validateBeforeSubmit();" />
                <asp:Button ID="ButtonCancelEdit" runat="server" CssClass="btn btn-cancel-edit" Text="انصراف از ویرایش" OnClick="ButtonCancelEdit_Click" CausesValidation="False" Visible="false" />
            </div>

            <div class="sections-list-header">
                <h4>ترتیب بخش‌ها (بکِش و جابه‌جا کن)</h4>
                <asp:Button ID="ButtonSaveOrder" runat="server" CssClass="btn btn-save-order" Text="💾 ذخیره ترتیب" OnClick="ButtonSaveOrder_Click" OnClientClick="updateOrderHiddenField();" />
            </div>

            <input type="hidden" id="HiddenFieldOrder" runat="server" />

            <div id="sectionsListWrapper">
                <asp:Repeater ID="RepeaterSections" runat="server" OnItemCommand="RepeaterSections_ItemCommand">
                    <ItemTemplate>
                        <div class="section-drag-row" draggable="true" data-id='<%# Eval("SectionId") %>'>
                            <span class="drag-handle">⠿⠿</span>
                            <span class="type-badge"><%# GetTypeLabel(Eval("SectionType").ToString()) %></span>
                            <div class="section-row-info">
                                <div class="section-row-title"><%# string.IsNullOrEmpty(Eval("Title").ToString()) ? "(بدون عنوان)" : Eval("Title") %></div>
                                <div class="section-row-details"><%# GetDetailsText(Eval("SectionType").ToString(), Eval("SourceFilter"), Eval("BannerWidth"), Eval("BannerHeight"), Eval("BannersPerRow")) %></div>
                            </div>
                            <div class="section-row-actions">
                                <asp:HyperLink runat="server" CssClass="btn-manage-images"
                                    NavigateUrl='<%# "~/admin/homeSectionBanners.aspx?sectionId=" + Eval("SectionId") %>'
                                    Visible='<%# Eval("SectionType").ToString() == "Banner" %>'>🖼 مدیریت تصاویر</asp:HyperLink>

                                <asp:LinkButton runat="server" CssClass='<%# (bool)Eval("IsActive") ? "btn-toggle-active is-active" : "btn-toggle-active is-inactive" %>'
                                    CommandName="ToggleActive" CommandArgument='<%# Eval("SectionId") %>' CausesValidation="False">
                                    <%# (bool)Eval("IsActive") ? "فعال" : "غیرفعال" %>
                                </asp:LinkButton>

                                <asp:LinkButton runat="server" CssClass="btn-edit-section" CommandName="EditSection" CommandArgument='<%# Eval("SectionId") %>' CausesValidation="False">✏ ویرایش</asp:LinkButton>

                                <asp:LinkButton runat="server" CssClass="btn-delete-section" CommandName="DeleteSection" CommandArgument='<%# Eval("SectionId") %>'
                                    CausesValidation="False" OnClientClick="return confirm('این بخش حذف شود؟');">حذف</asp:LinkButton>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>