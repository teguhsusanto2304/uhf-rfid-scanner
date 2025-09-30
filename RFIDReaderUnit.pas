unit RFIDReaderUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls,UHFReader18_Head,UHFReader18_DLL_Head, ComCtrls,
  ExtCtrls, Buttons, IdBaseComponent, IdComponent, IdTCPConnection,
  IdTCPClient, IdHTTP;

type
  TForm1 = class(TForm)
    GroupBox1: TGroupBox;
    Label62: TLabel;
    Edit6: TEdit;
    Label63: TLabel;
    Edit7: TEdit;
    Label64: TLabel;
    Edit8: TEdit;
    btnOpenConnection: TButton;
    btnCloseConnection: TButton;
    StatusBar1: TStatusBar;
    Panel1: TPanel;
    GroupBox_ReaderInfo: TGroupBox;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label8: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Edit_Version: TEdit;
    Edit_ComAdr: TEdit;
    Edit_scantime: TEdit;
    Edit_Type: TEdit;
    Button3: TButton;
    Edit_dmaxfre: TEdit;
    Edit_dminfre: TEdit;
    Edit_powerdBm: TEdit;
    EPCC1G2: TCheckBox;
    ISO180006B: TCheckBox;
    GroupBox2: TGroupBox;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label1: TLabel;
    Label7: TLabel;
    Label5: TLabel;
    Button5: TButton;
    ComboBox_baud: TComboBox;
    Edit_NewComAdr: TEdit;
    ComboBox_scantime: TComboBox;
    Button1: TButton;
    ComboBox_dminfre: TComboBox;
    ComboBox_dmaxfre: TComboBox;
    ComboBox_PowerDbm: TComboBox;
    CheckBox_SameFre: TCheckBox;
    GroupBox28: TGroupBox;
    RadioButton_band1: TRadioButton;
    RadioButton_band2: TRadioButton;
    RadioButton_band3: TRadioButton;
    RadioButton_band4: TRadioButton;
    RadioButton_band5: TRadioButton;
    GroupBox11: TGroupBox;
    ListView_EPC: TListView;
    GroupBox17: TGroupBox;
    Label25: TLabel;
    SpeedButton_Query: TSpeedButton;
    ComboBox_IntervalTime: TComboBox;
    GroupBox31: TGroupBox;
    Label52: TLabel;
    Label53: TLabel;
    Edit4: TEdit;
    Edit5: TEdit;
    CheckBox_TID: TCheckBox;
    Timer_Test_: TTimer;
    IdHTTP1: TIdHTTP;
    Label6: TLabel;
    Edit1: TEdit;
    Label9: TLabel;
    Edit2: TEdit;
    Label12: TLabel;
    Button2: TButton;
    Button4: TButton;
    procedure InitReaderList;
    procedure btnOpenConnectionClick(Sender: TObject);
    procedure Action_GetReaderInformationExecute(Sender: TObject);
    procedure AddCmdLog(cmd, cmdName: string; cmdRet: Byte; errorCode: LongInt = -1);
    procedure Action_OpenTestModeExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Timer_Test_Timer(Sender: TObject);
    procedure Action_InventoryExecute(Sender: TObject);
    function getStr(pStr: pchar; len: Integer): string;
    function getHexStr(sBinStr: string): string;
    procedure SendEPCToAPI(const EPCValue: string);
    procedure ExecuteHttpGet(EPCValue:String);
    procedure Button2Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
  private
    { Private declarations }
    fComAdr: Byte;
    fOpenComIndex: Integer;
    ComIsOpen:Boolean;
    fCmdRet: LongInt;
    fdminfre:Real;
    fdmaxfre: Real;
    ferrorcode:LongInt;
    fInventory_EPC_List: string;
    fIsInventoryScan: Boolean;
    fAppClosed: Boolean;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  frmcomportindex :longint;

implementation

{$R *.dfm}

procedure TForm1.btnOpenConnectionClick(Sender: TObject);
var
  Port:LongInt;
  IPaddr:string;
  openresult:LongInt;
begin
  Screen.Cursor := crHourGlass;
  try
    if(Edit6.Text='')then
    Exit;
    if(Edit7.Text='')then
    Exit;
    if(Edit8.Text='')then
    Exit;
    fComAdr := StrToInt('$' + Edit8.Text);
    Port:= StrToInt(Edit6.Text);
    IPaddr:=Trim(Edit7.Text);
    openresult:=OpenNetPort(Port,IPaddr,fComAdr,frmcomportindex) ;
    fOpenComIndex := frmcomportindex;
    if(openresult=0)then
    begin
      Action_GetReaderInformationExecute(Sender); //自动执行读取写卡器信息
      ComIsOpen:=True;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  if (fOpenComIndex <> -1) and
     (openresult <> $35)  and
     (openresult <> $30)  then
  begin

  end;
  if fOpenComIndex = -1 then
  begin
    Application.MessageBox('Tidak ditemukan', 'Kesalahan',MB_OK);
  end;

end;

procedure TForm1.Action_GetReaderInformationExecute(
  Sender: TObject);
  function getNoStr(no: Integer; noLen: Integer): string;
  begin
    result := intToStr(no);
    while Length(result) < noLen do
      result := '0' + result;
  end;
var
  TrType, VersionInfo: array[0..2] of Char;
  ReaderType, ScanTime,dmaxfre,dminfre,powerdBm,FreBand: Byte;
  i:Integer;
begin
  Edit_Version.Text := '';
  Edit_ComAdr.Text := '';
  Edit_ScanTime.Text := '';
  Edit_Type.text := '';
  ISO180006B.Checked:=False;
  EPCC1G2.Checked:=False;
  Edit_powerdBm.text := '';
  Edit_dminfre.text := '';
  Edit_dmaxfre.text := '';
  ComboBox_PowerDbm.Items.Clear;
  fCmdRet:=GetReaderInformation(fComAdr,@VersionInfo,ReaderType,@TrType, dmaxfre ,dminfre,powerdBm,
                                 ScanTime, frmComPortindex);
  Edit_Version.Text := getnostr(Ord(versioninfo[0]),2)+'.'+getnostr(Ord(versioninfo[1]),2);
  if(getnostr(Ord(versioninfo[1]),2)>='30')then
  begin
    for i:=0 to 30 do
    ComboBox_PowerDbm.Items.Add(IntToStr(i));
  end
  else
  begin
     for i:=0 to 18 do
    ComboBox_PowerDbm.Items.Add(IntToStr(i));
  end;
  Edit_ComAdr.Text := IntToHex(fComAdr,2);
  Edit_NewComAdr.Text := IntToHex(fComAdr,2);
  Edit_ScanTime.Text := inttostr(ScanTime)+'*100ms';
  ComboBox_scantime.ItemIndex:= scantime-3;
  Edit_powerdBm.Text   :=IntToStr(powerdBm);
  ComboBox_PowerDbm.ItemIndex:=powerDbm;
 FreBand:= ((dmaxfre and $c0)shr 4)or(dminfre shr 6) ;
 case FreBand of
 $00:begin
         RadioButton_band1.Checked:=True;
         fdminfre :=902.6+(dminfre and $3F)*0.4;
         fdmaxfre :=902.6+(dmaxfre and $3F)*0.4;
     end;
 $01:begin
         RadioButton_band2.Checked:=True;
         fdminfre := 920.125+(dminfre and $3F)*0.25;
         fdmaxfre := 920.125+(dmaxfre and $3F)*0.25;
     end;
 $02:begin
         RadioButton_band3.Checked:=True;
         fdminfre := 902.75+(dminfre and $3F)*0.5;
         fdmaxfre := 902.75+(dmaxfre and $3F)*0.5;
     end;
 $03:begin
         RadioButton_band4.Checked:=True;
         fdminfre := 917.1+(dminfre and $3F)*0.2;
         fdmaxfre := 917.1+(dmaxfre and $3F)*0.2;
     end;
 $04:begin
         RadioButton_band5.Checked:=True;
         fdminfre := 865.1+(dminfre and $3F)*0.2;
         fdmaxfre := 865.1+(dmaxfre and $3F)*0.2;
     end;
 end;
  Edit_dminfre.Text := FloatToStr(fdminfre)+'MHz';
  Edit_dmaxfre.Text := FloatToStr(fdmaxfre)+'MHz';
  if fdmaxfre<>fdminfre then
  CheckBox_SameFre.Checked:=False;
  ComboBox_dminfre.ItemIndex:=dminfre and $3F;
  ComboBox_dmaxfre.ItemIndex:=dmaxfre and $3F;
  case ReaderType of
      $06: begin
           Edit_Type.text := '';
           end;
      $03: begin
           Edit_Type.text := '';
           end;
      $09: begin
           Edit_Type.text := 'UHFReader18';
           end;
      $89: begin
           Edit_Type.text := 'UHFReader18';
           end;
  end;
    if (ord(TrType[0]) and $02) = $02 then //第二个字节低第四位代表支持的协议“ISO/IEC 15693”
    begin
    ISO180006B.Checked:=True;
    EPCC1G2.Checked:=True;
    end
    else
    begin
    ISO180006B.Checked:=False;
    EPCC1G2.Checked:=False;
    end;  
  AddCmdLog('GetReaderInformation','GetReaderInformation', fCmdRet);

end;

procedure TForm1.AddCmdLog(cmd, cmdName: string; cmdRet: Byte;
  errorCode: Integer);
var
  s: string;
begin
  if cmdRet <> 0 then
  begin
    s := ' “' + cmdName + '” Command Response=0x' + IntToHex(cmdRet, 2) + '(' + UHFReader18_GetReturnCodeDesc(cmdRet) + ')';
    if ErrorCode <> -1 then
    begin
        s := s + #13#10 + 'ErrorCode=0x' + IntToHex(ErrorCode, 2) + '(' + UHFReader18_GetErrorCodeDesc(ErrorCode) + ')';
      Application.MessageBox(pchar(s), 'Error Information', MB_ICONINFORMATION);
    end;
  end;
  ferrorcode:=-1;
  if cmdRet = 0 then
    StatusBar1.Panels.Items[0].text := FormatDateTime('hh:mm:ss', Now) + ' “' + cmdName + '” : successfully'
  else
    StatusBar1.Panels.Items[0].text := FormatDateTime('hh:mm:ss', Now) + '' + s;


end;

procedure TForm1.Action_OpenTestModeExecute(Sender: TObject);
begin
  if(CheckBox_TID.Checked)then
  begin
    if(Length(Edit4.Text)<>2)or(Length(Edit5.Text)<>2)then
    begin
     StatusBar1.Panels[0].Text:='TID Parameter Error';
     SpeedButton_Query.down:=False;
     Exit;
    end;
  end;
  if not (SpeedButton_Query.down) then
  begin
    AddCmdLog('Inventory', 'Exit Query', 0);
    Timer_Test_.Enabled:=False;
    Edit4.Enabled:=true;
    Edit5.Enabled:=true;
    CheckBox_TID.Enabled:=True;
  end
  else
  begin
    fInventory_EPC_List := ''; //先清除原来的缓冲
    ListView_EPC.Items.Clear;
    Timer_Test_.Enabled:=True;
    ListView_EPC.Clear;
    //ComboBox_EPC1.Clear;
    //ComboBox_EPC2.Clear;
    //ComboBox_EPC3.Clear;
    //ComboBox_EPC4.Clear;
    //ComboBox_EPC5.Clear;
    //ComboBox_EPC6.Clear;
    //CheckBox1.Checked:=False;
    //Edit4.Enabled:=False;
    //Edit5.Enabled:=False;
    //CheckBox_TID.Enabled:=False;
  end;
end;

procedure TForm1.InitReaderList;
var
  i:Integer;
begin
  for i:=0 to 62 do
  begin
    ComboBox_dminfre.Items.Add(floattostr(902.6+i*0.4)+' MHz');
    ComboBox_dmaxfre.Items.Add( floattostr(902.6+i*0.4)+' MHz');
  end;
  ComboBox_dminfre.ItemIndex := 0;
  ComboBox_dmaxfre.ItemIndex := 62;
  for i:=$03 to $ff do
  ComboBox_scantime.Items.Add(IntToStr(i)+'*100ms');
  ComboBox_scantime.ItemIndex := 7;
  i:=40;
  while i<=300 do
  begin
  ComboBox_IntervalTime.Items.Add(IntToStr(i)+'ms');
  i:=i+10;
  end;
  ComboBox_IntervalTime.ItemIndex :=1;
  {for i:= 0 to 6 do
  ComboBox_BlockNum.Items.Add(IntToStr(i*2)+'and'+IntToStr(i*2+1));
  ComboBox_BlockNum.ItemIndex :=0;
  i:=40;
  while i<=300 do
  begin
  ComboBox_IntervalTime_6B.Items.Add(IntToStr(i)+'ms');
  i:=i+10;
  end;
  ComboBox_IntervalTime_6B.ItemIndex :=1;

   for i:= 0 to 255 do
   ComboBox1.Items.Add(IntToStr(i)+'*10ms');
   ComboBox1.ItemIndex :=30;
   for i:= 1 to 255 do
   ComboBox2.Items.Add(IntToStr(i)+'*10us');
   ComboBox2.ItemIndex :=9;
      for i:= 1 to 255 do
   ComboBox3.Items.Add(IntToStr(i)+'*100us');
   ComboBox3.ItemIndex :=14;
   for i:= 0 to 255 do
   ComboBox6.Items.Add(IntToStr(i)+'*1s');
   ComboBox6.ItemIndex :=0;
      for i:= 1 to 32 do
   ComboBox5.Items.Add(IntToStr(i));
   ComboBox5.ItemIndex :=0;
   ComboBox4.ItemIndex :=0;
   ComboBox_PowerDbm.ItemIndex:=30;
   ComboBox7.ItemIndex :=8;

   ComboBox8.ItemIndex :=0;

    for i:=0 to 254 do
   ComboBox_tigTime.Items.Add(IntToStr(i)+'*1s');
   ComboBox_tigTime.ItemIndex:=0;   //

   for i:=0 to 100 do
   ComboBox_OffsetTime.Items.Add(IntToStr(i)+'*1ms');
   ComboBox_OffsetTime.ItemIndex:=5;   }

end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  InitReaderList;
end;

procedure TForm1.Timer_Test_Timer(Sender: TObject);
begin
if fisinventoryscan then    Exit;
    Action_inventoryExecute(sender);
end;

procedure TForm1.Action_InventoryExecute(Sender: TObject);
  procedure ChangeSubItem1(aListItem: TListItem; subItemIndex: Integer; ItemText: string);
  begin
    if aListItem.SubItems[subItemIndex] = ItemText then
    begin
      if (aListItem.SubItems[2]='99999') or (aListItem.SubItems[2]='')then              //aListItem.SubItems[2]为次数
       aListItem.SubItems[2]:='0'                        //aListItem.SubItems[0]为 EPC号
      else
      begin
       aListItem.SubItems[2]:= IntToStr(StrToInt(aListItem.SubItems[2])+1);
       exit; //内容相同则不需要修改，可以不闪烁
      end;
    end;
    aListItem.SubItems[2]:='1';
    aListItem.SubItems[subItemIndex] := ItemText;

  end;
  procedure ChangeSubItem2(aListItem: TListItem; subItemIndex: Integer; ItemText: string);
  begin
    if aListItem.SubItems[subItemIndex] = ItemText then         //aListItem.SubItems[1]为 EPC长度
    exit; //内容相同则不需要修改，可以不闪烁
    aListItem.SubItems[subItemIndex] := ItemText;
  end;
var
  CardNum:Integer;
  EPClen,m,Totallen:Integer;
  EPC: array[0..5000] of Char;
  isonlistview:Boolean;
  CardIndex: Integer;
  temps: string;
  s, sEPC: string;
  aListItem: TListItem;
  i: integer;
  AdrTID,LenTID,TIDFlag:Byte;
begin
  aListItem:=nil;
   if(CheckBox_TID.Checked)then
  begin
    AdrTID:=StrToInt('$'+Trim(Edit4.Text));
    LenTID:=StrToInt('$'+Trim(Edit5.Text));
    TIDFlag:=1;
  end
  else
  begin
    AdrTID:=0;
    LenTID:=0;
    TIDFlag:=0;
  end;
  fIsInventoryScan := true;
  try
  fCmdRet :=Inventory_G2(fComAdr,AdrTID,LenTID,TIDFlag,@EPC,Totallen,CardNum,frmcomportindex);
    if  (fCmdRet = $01)or (fCmdRet = $02)or (fCmdRet = $03)or (fCmdRet = $04)or(fCmdRet = $FB)  then //代表已查找结束，并且内容有发生变化
    begin
       temps :=getStr(EPC,Totallen);
      begin
        fInventory_EPC_List := tempS;            //存贮记录
          m:=1;
        for CardIndex := 1 to CardNum do
        begin
            EPClen:=ord(tempS[m])+1;
            sEPC := copy(tempS,m,EPClen) ;
            m:=m+EPClen;
            if Length(sEPC) <> EPClen then Continue;
            s := getHexStr(sEPC);
          isonlistview:=False;

          for i:=1 to ListView_EPC.Items.Count do      //判断是否在Listview列表内
          begin
            if copy(s, 3, Length(s))=(ListView_EPC.Items[i - 1]).SubItems[0] then
            begin
            //how hit api and send the (ListView_EPC.Items[i - 1]).SubItems[0] value
             ExecuteHttpGet((ListView_EPC.Items[i - 1]).SubItems[0]);
             aListItem := ListView_EPC.Items[i - 1];
             isonlistview:=True;
            end;
          end;
          if (not isonlistview) then
          begin
            aListItem := ListView_EPC.Items.Add;
            aListItem.Caption := IntToStr(aListItem.Index + 1);
            aListItem.SubItems.Add('');
            aListItem.SubItems.Add('');
            aListItem.SubItems.Add('');
            aListItem.SubItems.Add('');
            aListItem.SubItems.Add('');
            aListItem := ListView_EPC.Items[ListView_EPC.Items.Count - 1];
            ChangeSubItem2(aListItem, 1, IntToHex(ord(sEPC[1]), 2));
            if(not CheckBox_TID.Checked)then
            begin
              {ComboBox_EPC1.Items.Add(copy(s, 3, Length(s)-2));
              ComboBox_EPC2.Items.Add(copy(s, 3, Length(s)-2));
              ComboBox_EPC3.Items.Add(copy(s, 3, Length(s)-2));
              ComboBox_EPC4.Items.Add(copy(s, 3, Length(s)-2));
              ComboBox_EPC5.Items.Add(copy(s, 3, Length(s)-2));
              ComboBox_EPC6.Items.Add(copy(s, 3, Length(s)-2));  }
            end;
          end;
          ChangeSubItem1(aListItem, 0, copy(s, 3, Length(s)-2));
          if(not CheckBox_TID.Checked)then
          begin
            {ComboBox_EPC1.Itemindex:=0;
            ComboBox_EPC2.Itemindex:=0;
            ComboBox_EPC3.Itemindex:=0;
            ComboBox_EPC4.Itemindex:=0;
            ComboBox_EPC5.Itemindex:=0;
            ComboBox_EPC6.Itemindex:=0; }
          end;
        end;
      end;
    end;
    if Timer_Test_.Enabled then
    begin
        if  fCmdRet<>0 then
        AddCmdLog('Inventory', 'Query Tag', fCmdRet);
    end;
  finally
     fIsInventoryScan := False;
  end;
  if fAppClosed then Close;
end;

function TForm1.getStr(pStr: pchar; len: Integer): string;
var
  i: Integer;
begin
  result := '';
  for i := 0 to len - 1 do
    result := result + (pStr + i)^;
end;

function TForm1.getHexStr(sBinStr: string): string;
var
  i: Integer;
begin
  result := '';
  for i := 1 to Length(sBinStr) do
    result := result + IntToHex(ord(sBinStr[i]), 2);

end;

procedure TForm1.SendEPCToAPI(const EPCValue: string);
const
  // Base URL for your API endpoint
  API_BASE_URL = 'http://localhost:8000/';
  API_PATH = '/index.php';
var
  URL: string;
  Response: string;
  FullURL: string;
begin
  // 1. Construct the full URL with the EPC value as a query parameter
  URL := API_BASE_URL + '?epc=' + EPCValue;
  FullURL := Format('http://%s:%d%s?epc=%s', [
    IdHTTP1.Host, 
    IdHTTP1.Port, 
    API_PATH,
    EPCValue // Ensure EPC is properly encoded
  ]);

  try
    // 2. Execute the GET request
    // Note: The IdHTTP1 component must be placed on the form.
    showmessage(FullURL);
    //Response := IdHTTP1.Get(FullURL);
    IdHTTP1.Get('http://localhost:8000/index.php?epc=12345A');

    // 3. Handle the response (optional)
    // ShowMessage('API Success: ' + Response); // Uncomment for debugging
  except
    on E: Exception do
    begin
      // 4. Handle errors (e.g., network error, server not found)
      ShowMessage('API Error for EPC ' + EPCValue + ': ' + E.Message);
    end;
  end;
end;



procedure TForm1.ExecuteHttpGet(EPCValue:String);
var
  URL: string;
  ResponseText: string;
  HTTPClient: TIdHTTP;
begin
  // 1. Define the EPC value and the target URL

  
  // NOTE: IdHTTP handles the URL encoding for simple parameters, 
  // but for maximum safety, you should use TIdURI.URLEncode if the EPCValue is a variable.
  // For this example, we'll keep it simple for the literal call.
  
  // The full URL to hit
  URL := 'http://192.168.1.4:8000/index.php?epc=' + EPCValue;

  // 2. Execute the GET request
  HTTPClient := TIdHTTP.Create(Self);
  try
    // TIdHTTP.Get() returns the server's response content as a string.
    ResponseText := HTTPClient.Get(URL);
    
    //ShowMessage(ResponseText);

  except
    on E: EIdHTTPProtocolException do
    begin
      // Handle HTTP-specific errors (e.g., 404 Not Found, 500 Server Error)
      ShowMessage('HTTP Error  '+ E.Message);
    end;
    on E: Exception do
    begin
      // Handle generic errors (e.g., Socket Error #10061 Connection Refused)
      ShowMessage('Network/General Error: ' + E.Message);
    end;
  end;
end;

function IsRestServiceAvailable(const AURL: string): Boolean;
var
  IdHTTP: TIdHTTP;
  ResponseText: string;
begin
  // Assume failure unless proven otherwise
  Result := False;
  IdHTTP := TIdHTTP.Create(nil);
  
  // Set a timeout to prevent your app from freezing if the server is down
  IdHTTP.ReadTimeout := 5000; // 5 seconds
  //IdHTTP.ConnectTimeout := 5000; // 5 seconds
  
  try
    // Use the Head or Get method on a known endpoint.
    // HEAD is often preferred as it requests only headers, not the full body.
    try
      IdHTTP.Head(AURL);
      
      // Check the HTTP Status Code (ResponseCode is a TIdHTTP property)
      // 200 (OK) is the best, but 404/405/401 might also indicate the *server* is alive.
      // 405 (Method Not Allowed) or 401 (Unauthorized) often means the URL exists, 
      // but the method/authentication failed, which still means the service is "reachable."
      // The most reliable check is for any code < 400.
      if (IdHTTP.ResponseCode >= 200) and (IdHTTP.ResponseCode < 400) then
      begin
        Result := True;
      end
      // You may choose to also consider 404 (Not Found) or 405 as "available server"
      // else if (IdHTTP.ResponseCode = 404) or (IdHTTP.ResponseCode = 405) then
      // begin
      //   Result := True; 
      // end;

    except
      // If any exception (connection refused, timeout, DNS failure, etc.) occurs, 
      // the service is definitively not available or reachable.
      on E: Exception do
      begin
        // Optionally log the error: E.Message
        Result := False;
      end;
    end;
  finally
    IdHTTP.Free;
  end;
end;

function RunPHPServer(const HostAndPort: string): Boolean;
var
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  CmdLine: string;
begin
  Result := False;

  // The full command to execute (using 'cmd /c' is often safer for complex commands,
  // but running 'php.exe' directly is cleaner for a long-running server).
  // We call 'php.exe' and pass the arguments directly.
  CmdLine := Format('php.exe -S %s', [HostAndPort]);

  // Initialize data structures
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);
  
  // Flag to show the PHP console window
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := SW_SHOWNORMAL; 

  // Create the process
  if CreateProcess(
    nil,                        // Application name (nil because it's in CmdLine)
    PChar(CmdLine),             // Command Line: "php.exe -S 192.168.1.4:8000"
    nil,                        // Process security attributes
    nil,                        // Thread security attributes
    False,                      // Inherit handles
    CREATE_NEW_CONSOLE,         // Creation flags: Ensures a new console window is created
    nil,                        // Environment
    nil,                        // Current directory (uses current app directory)
    StartupInfo,
    ProcessInfo
  ) then
  begin
    Result := True;
    // IMPORTANT: Close the handles immediately since we don't need to wait or monitor them
    CloseHandle(ProcessInfo.hProcess);
    CloseHandle(ProcessInfo.hThread);
  end
  else
  begin
    // Handle CreateProcess failure (e.g., php.exe not found)
    ShowMessage('Failed to start PHP server. Error: ' + SysErrorMessage(GetLastError));
  end;
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
if IsRestServiceAvailable('http://'+Edit1.Text+':'+edit2.Text+'/') then
  begin
    ShowMessage('Service API sedang aktif.');
  end
  else
  begin
    ShowMessage('Service API tidak aktif.');
  end;
end;

procedure TForm1.Button4Click(Sender: TObject);
begin
if RunPHPServer(Edit1.Text+':'+edit2.Text) then
  begin
    ShowMessage('Servis API telah diaktifkan, mohon tidak menutup command prompt.');
  end;
end;

end.
