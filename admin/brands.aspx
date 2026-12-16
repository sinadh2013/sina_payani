<%--شروع ای اس پی ایکس برند--%>
<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="brands.aspx.cs" Inherits="admin_Default" %>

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
        .page-card-header h3 { margin: 0; color: #222; font-weight: 700; }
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
        .btn-add-row:hover { background-color: #222 !important; color: #D4AF37 !important; transform: translateY(-2px); }
        .msg-box { padding: 10px 15px; border-radius: 8px; font-size: 13px; font-weight: 600; margin-bottom: 15px; }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }

        .table-responsive { border-radius: 10px; overflow: visible; border: 1px solid #f0f0f0; }
        .grid-cool { margin-bottom: 0; }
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
        .grid-cool td { padding: 12px 15px !important; vertical-align: middle !important; border-color: #f5f5f5 !important; }
        .grid-cool tbody tr:hover { background-color: #fffbea !important; }
        .grid-cool .alt-row { background-color: #fafafa; }

        .btn-edit, .btn-delete, .btn-update, .btn-cancel {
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
        .btn-update { background-color: #222; color: #D4AF37; }
        .btn-update:hover { background-color: #D4AF37; color: #222; }
        .btn-cancel { background-color: #f0f0f0; color: #555; }
        .btn-cancel:hover { background-color: #ddd; }

        .btn-products {
            background-color: #222;
            color: #D4AF37;
            display: inline-block;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none !important;
        }
        .btn-products:hover { background-color: #D4AF37; color: #222; }

        .grid-cool input[type="checkbox"] { transform: scale(1.3); accent-color: #D4AF37; }
        .grid-cool .pagination-row { background-color: #fafafa !important; }
        .grid-cool .pagination-row a,
        .grid-cool .pagination-row span { color: #222 !important; font-weight: 600; padding: 4px 10px; }

        .brand-thumb { width: 56px; height: 56px; object-fit: cover; border-radius: 10px; border: 1px solid #eee; background-color: #fafafa; }
        .brand-image-hint { font-size: 10.5px; color: #a67c00; display: block; margin-top: 3px; }
        .brand-cropped-badge {
            font-size: 11px; color: #28a745; font-weight: 700;
            display: none; align-items: center; gap: 6px; margin-top: 4px;
        }
        .brand-cropped-badge img { width: 34px; height: 34px; object-fit: cover; border-radius: 6px; border: 1px solid #ddd; }

        .crop-modal-overlay {
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0,0,0,0.65); z-index: 9999;
            display: none; align-items: center; justify-content: center;
        }
        .crop-modal-box {
            background: #fff; border-radius: 14px; padding: 22px;
            width: 520px; max-width: 95vw; max-height: 92vh; overflow: auto;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
        }
        .crop-modal-box h4 { margin: 0 0 6px; color: #222; font-weight: 800; }
        .crop-modal-box p.crop-hint { font-size: 12.5px; color: #888; margin: 0 0 15px; }
        .crop-image-wrapper {
            position: relative; width: 100%; display: flex; justify-content: center;
            background: #f5f5f5; border-radius: 10px; overflow: hidden; user-select: none;
        }
        .crop-image-wrapper img { max-width: 100%; display: block; pointer-events: none; }
        .crop-box {
            position: absolute; border: 2px dashed #D4AF37;
            box-shadow: 0 0 0 2000px rgba(0,0,0,0.45); cursor: move; box-sizing: border-box;
        }
        .crop-box-handle { position: absolute; width: 14px; height: 14px; background: #D4AF37; border: 2px solid #222; border-radius: 50%; }
        .crop-box-handle.nw { top: -8px; left: -8px; cursor: nwse-resize; }
        .crop-box-handle.ne { top: -8px; right: -8px; cursor: nesw-resize; }
        .crop-box-handle.sw { bottom: -8px; left: -8px; cursor: nesw-resize; }
        .crop-box-handle.se { bottom: -8px; right: -8px; cursor: nwse-resize; }
        .crop-modal-buttons { display: flex; gap: 10px; margin-top: 18px; justify-content: flex-end; }
        .btn-confirm-crop { background: #D4AF37; color: #222; border: none; padding: 8px 22px; border-radius: 20px; font-weight: 700; font-size: 13px; cursor: pointer; }
        .btn-cancel-crop { background: #f0f0f0; color: #555; border: none; padding: 8px 22px; border-radius: 20px; font-weight: 700; font-size: 13px; cursor: pointer; }
    </style>
    <script type="text/javascript">
        var BRAND_REQUIRED_SIZE = 500;

        var brandOverlay, brandWrapper, brandCropImg, brandCropBoxEl;
        var bBox = { x: 0, y: 0, w: 0, h: 0 };
        var bDragMode = null, bDragStart = { x: 0, y: 0 }, bBoxStart = { x: 0, y: 0, w: 0, h: 0 };
        var bMinSize = 50;
        var activeBrandRow = null;

        function bClamp(v, min, max) { return Math.max(min, Math.min(v, max)); }

        function initBrandCropUi() {
            brandOverlay = document.getElementById('brandCropOverlay');
            brandWrapper = document.getElementById('brandCropWrapper');
            brandCropImg = document.getElementById('brandCropTargetImg');

            document.getElementById('btnBrandCancelCrop').addEventListener('click', closeBrandCropModal);
            document.getElementById('btnBrandConfirmCrop').addEventListener('click', confirmBrandCrop);

            document.addEventListener('mousemove', onBrandDragMove);
            document.addEventListener('mouseup', function () { bDragMode = null; });
        }

        function onBrandImageSelected(input) {
            activeBrandRow = input.closest('tr');
            var badge = activeBrandRow.querySelector('.brand-cropped-badge');
            var hf = activeBrandRow.querySelector('.brand-cropped-data-field');
            if (badge) badge.style.display = 'none';
            if (hf) hf.value = '';

            if (!input.files || !input.files[0]) return;
            var file = input.files[0];
            var reader = new FileReader();

            reader.onload = function (e) {
                var img = new Image();
                img.onload = function () {
                    if (img.width === BRAND_REQUIRED_SIZE && img.height === BRAND_REQUIRED_SIZE) {
                        return;
                    }
                    brandCropImg.onload = function () {
                        brandOverlay.style.display = 'flex';
                        buildBrandCropBox();
                    };
                    brandCropImg.src = e.target.result;
                };
                img.src = e.target.result;
            };
            reader.readAsDataURL(file);
        }

        function buildBrandCropBox() {
            if (brandCropBoxEl) brandCropBoxEl.remove();

            var dispW = brandCropImg.clientWidth;
            var dispH = brandCropImg.clientHeight;

            var size = Math.min(dispW, dispH);
            bBox.w = size; bBox.h = size;
            bBox.x = (dispW - size) / 2;
            bBox.y = (dispH - size) / 2;

            brandCropBoxEl = document.createElement('div');
            brandCropBoxEl.className = 'crop-box';
            brandCropBoxEl.innerHTML =
                '<div class="crop-box-handle nw"></div><div class="crop-box-handle ne"></div>' +
                '<div class="crop-box-handle sw"></div><div class="crop-box-handle se"></div>';
            brandWrapper.appendChild(brandCropBoxEl);
            renderBrandBox();

            brandCropBoxEl.addEventListener('mousedown', function (e) {
                bDragMode = e.target.classList.contains('crop-box-handle') ? e.target.classList[1] : 'move';
                bDragStart.x = e.clientX; bDragStart.y = e.clientY;
                bBoxStart.x = bBox.x; bBoxStart.y = bBox.y; bBoxStart.w = bBox.w; bBoxStart.h = bBox.h;
                e.preventDefault();
            });
        }

        function renderBrandBox() {
            brandCropBoxEl.style.left = bBox.x + 'px';
            brandCropBoxEl.style.top = bBox.y + 'px';
            brandCropBoxEl.style.width = bBox.w + 'px';
            brandCropBoxEl.style.height = bBox.h + 'px';
        }

        function onBrandDragMove(e) {
            if (!bDragMode || !brandCropBoxEl) return;

            var dx = e.clientX - bDragStart.x;
            var dy = e.clientY - bDragStart.y;
            var maxW = brandCropImg.clientWidth;
            var maxH = brandCropImg.clientHeight;

            if (bDragMode === 'move') {
                bBox.x = bClamp(bBoxStart.x + dx, 0, maxW - bBox.w);
                bBox.y = bClamp(bBoxStart.y + dy, 0, maxH - bBox.h);
            } else {
                var newSize, newX, newY;
                if (bDragMode === 'se') {
                    newSize = bClamp(Math.max(bBoxStart.w + dx, bBoxStart.h + dy), bMinSize, Math.min(maxW - bBoxStart.x, maxH - bBoxStart.y));
                    bBox.x = bBoxStart.x; bBox.y = bBoxStart.y; bBox.w = newSize; bBox.h = newSize;
                } else if (bDragMode === 'ne') {
                    newSize = bClamp(Math.max(bBoxStart.w + dx, bBoxStart.h - dy), bMinSize, Math.min(maxW - bBoxStart.x, bBoxStart.y + bBoxStart.h));
                    newY = bBoxStart.y + (bBoxStart.h - newSize);
                    bBox.x = bBoxStart.x; bBox.y = newY; bBox.w = newSize; bBox.h = newSize;
                } else if (bDragMode === 'sw') {
                    newSize = bClamp(Math.max(bBoxStart.w - dx, bBoxStart.h + dy), bMinSize, Math.min(bBoxStart.x + bBoxStart.w, maxH - bBoxStart.y));
                    newX = bBoxStart.x + (bBoxStart.w - newSize);
                    bBox.x = newX; bBox.y = bBoxStart.y; bBox.w = newSize; bBox.h = newSize;
                } else if (bDragMode === 'nw') {
                    newSize = bClamp(Math.max(bBoxStart.w - dx, bBoxStart.h - dy), bMinSize, Math.min(bBoxStart.x + bBoxStart.w, bBoxStart.y + bBoxStart.h));
                    newX = bBoxStart.x + (bBoxStart.w - newSize);
                    newY = bBoxStart.y + (bBoxStart.h - newSize);
                    bBox.x = newX; bBox.y = newY; bBox.w = newSize; bBox.h = newSize;
                }
            }
            renderBrandBox();
        }

        function confirmBrandCrop() {
            var scale = brandCropImg.naturalWidth / brandCropImg.clientWidth;
            var sx = Math.round(bBox.x * scale);
            var sy = Math.round(bBox.y * scale);
            var sSize = Math.round(bBox.w * scale);

            var canvas = document.createElement('canvas');
            canvas.width = BRAND_REQUIRED_SIZE;
            canvas.height = BRAND_REQUIRED_SIZE;
            var ctx = canvas.getContext('2d');
            ctx.drawImage(brandCropImg, sx, sy, sSize, sSize, 0, 0, BRAND_REQUIRED_SIZE, BRAND_REQUIRED_SIZE);

            var dataUrl = canvas.toDataURL('image/png');

            if (activeBrandRow) {
                var hf = activeBrandRow.querySelector('.brand-cropped-data-field');
                var badge = activeBrandRow.querySelector('.brand-cropped-badge');
                if (hf) hf.value = dataUrl;
                if (badge) {
                    badge.querySelector('img').src = dataUrl;
                    badge.style.display = 'flex';
                }
            }

            closeBrandCropModal();
        }

        function closeBrandCropModal() {
            brandOverlay.style.display = 'none';
            if (brandCropBoxEl) { brandCropBoxEl.remove(); brandCropBoxEl = null; }
        }

        document.addEventListener('DOMContentLoaded', initBrandCropUi);
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>مدیریت برندها</h3>
                <asp:Button ID="Button1" CssClass="btn btn-add-row" runat="server" Text="+ افزودن ردیف" OnClick="Button1_Click" />
            </div>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <asp:SqlDataSource ID="SqlDataSource1" runat="server" ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                DeleteCommand="DELETE FROM [brands] WHERE [id] = @id"
                InsertCommand="INSERT INTO [brands] ([barndName], [tikActive], [updator], [updateTime_miladi], [updateTime_shamsi]) VALUES (@barndName, @tikActive, @updator, @updateTime_miladi, @updateTime_shamsi)"
                SelectCommand="SELECT * FROM [brands]"
                UpdateCommand="UPDATE [brands] SET [barndName] = @barndName, [tikActive] = @tikActive, [BrandImage] = @BrandImage, [updator] = @updator, [updateTime_miladi] = @updateTime_miladi, [updateTime_shamsi] = @updateTime_shamsi WHERE [id] = @id">
                <DeleteParameters>
                    <asp:Parameter Name="id" Type="Int32" />
                </DeleteParameters>
                <InsertParameters>
                    <asp:Parameter Name="barndName" Type="String" />
                    <asp:Parameter Name="tikActive" Type="Boolean" />
                    <asp:Parameter Name="updator" Type="String" />
                    <asp:Parameter Name="updateTime_miladi" Type="DateTime" />
                    <asp:Parameter Name="updateTime_shamsi" Type="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="barndName" Type="String" />
                    <asp:Parameter Name="tikActive" Type="Boolean" />
                    <asp:Parameter Name="BrandImage" Type="String" />
                    <asp:Parameter Name="updator" Type="String" />
                    <asp:Parameter Name="updateTime_miladi" Type="DateTime" />
                    <asp:Parameter Name="updateTime_shamsi" Type="String" />
                    <asp:Parameter Name="id" Type="Int32" />
                </UpdateParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridView1" CssClass="table table-hover grid-cool" runat="server"
                    AllowSorting="True" AutoGenerateColumns="False" DataKeyNames="id"
                    DataSourceID="SqlDataSource1"
                    AlternateRowStyle-CssClass="alt-row"
                    PagerStyle-CssClass="pagination-row"
                    AllowPaging="True"
                    GridLines="None"
                    OnRowDataBound="GridView1_RowDataBound"
                    OnRowUpdating="GridView1_RowUpdating">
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

                        <asp:TemplateField HeaderText="محصولات" ShowHeader="True">
                            <ItemTemplate>
                                <asp:HyperLink ID="HyperLink1" runat="server" CssClass="btn-products"
                                    NavigateUrl='<%# "~/admin/mahsoolat.aspx?brandId=" + Eval("id") %>'
                                    Text="محصولات"></asp:HyperLink>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="عکس برند">
                            <ItemTemplate>
                                <img class="brand-thumb" src='<%# GetBrandImageUrl(Eval("BrandImage")) %>' alt="" />
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:FileUpload ID="FileUploadBrandImage" runat="server" CssClass="brand-file-input" onchange="onBrandImageSelected(this);" />
                                <span class="brand-image-hint">سایز نهایی همیشه ۵۰۰×۵۰۰ می‌شه؛ اگه سایزت فرق داشت، خودکار پنجره‌ی برش باز می‌شه.</span>
                                <span class="brand-cropped-badge"><img src="" alt="" /> برش انجام شد ✔</span>
                                <input type="hidden" id="HiddenFieldCroppedBrandImage" runat="server" class="brand-cropped-data-field" />
                                <asp:Label ID="Label_CurrentBrandImage" runat="server" Text='<%# Eval("BrandImage") %>' Visible="false"></asp:Label>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="barndName" HeaderText="barndName" SortExpression="barndName" />
                        <asp:CheckBoxField DataField="tikActive" HeaderText="tikActive" SortExpression="tikActive" />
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
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

    <div id="brandCropOverlay" class="crop-modal-overlay">
        <div class="crop-modal-box">
            <h4>برش لوگوی برند</h4>
            <p class="crop-hint">کادر طلایی رو جابه‌جا یا بزرگ/کوچیک کن؛ همیشه مربعیه، خروجی نهایی دقیقاً ۵۰۰×۵۰۰ می‌شه.</p>
            <div class="crop-image-wrapper" id="brandCropWrapper">
                <img id="brandCropTargetImg" src="" alt="" />
            </div>
            <div class="crop-modal-buttons">
                <button type="button" id="btnBrandConfirmCrop" class="btn-confirm-crop">تایید برش</button>
                <button type="button" id="btnBrandCancelCrop" class="btn-cancel-crop">انصراف</button>
            </div>
        </div>
    </div>
</asp:Content>
<%--پایان ای اس پی ایکس برند--%>