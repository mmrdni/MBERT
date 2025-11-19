function varargout = MBERT(varargin)
% MBERT MATLAB code for MBERT.fig
%      MBERT, by itself, creates a new MBERT or raises the existing
%      singleton*.
%
%      H = MBERT returns the handle to a new MBERT or the handle to
%      the existing singleton*.
%
%      MBERT('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MBERT.M with the given input arguments.
%
%      MBERT('Property','Value',...) creates a new MBERT or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before MBERT_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to MBERT_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help MBERT

% Last Modified by GUIDE v2.5 01-Jun-2016 20:56:02

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @MBERT_OpeningFcn, ...
                   'gui_OutputFcn',  @MBERT_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end

% End initialization code - DO NOT EDIT


% --- Executes just before MBERT is made visible.
function MBERT_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to MBERT (see VARARGIN)

% Choose default command line output for MBERT
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);
% UIWAIT makes MBERT wait for user response (see UIRESUME)
% uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = MBERT_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
% hold on
% for ii=1:10
%     pause(1)
%     %set(handles.edit1,'String',num2str(ii));
%     plot(handles.axes1,ii,ii,'*')
% end
global srl isconnect;% srl2;
isconnect = 0;
ldips16=0;ldips3=0;ldips1=0;
list=instrhwinfo ('serial');
coms = list.AvailableSerialPorts;
%comsnumber = length(coms);
if (isempty(coms))
    set(handles.edit9,'String','NOT CONNECTED, PLEASE RESTART THE PROGRAM');
    pause(2);error('Error');
end
[A B] = system('reg query HKLM\SYSTEM\CurrentControlSet\Enum\USB /v PortName /s');
com_brtpoint = strfind(B,'VID_10C4&PID_EA60\0001'); %44547891
if (isempty(com_brtpoint))
   set(handles.edit9,'String','Device Not Found');
   pause(2);error('Error');
end
%com_eyepoint = strfind(B,'VID_10C4&PID_EA60\44547891');
com_pointer = strfind(B,'COM');
for j=1:length(com_pointer)
    if (com_pointer(j) > com_brtpoint)
        tpt = com_pointer(j);
        brtstr = B(tpt:tpt+3);
        break
    end
end
% if (isempty(com_eyepoint))   
%    set(handles.text10,'String','Eye diagram not available');
% else
%     for j=1:length(com_pointer)
%         if (com_pointer(j) > com_eyepoint)
%             i_tpt = com_pointer(j);
%             eyestr = B(i_tpt:i_tpt+3);
%             break
%         end
%     end
% end
%load('q.mat');
srl = serial(char(brtstr));
set(srl,'BaudRate',921600,'Parity','none','StopBits',2.0,'DataBits',8);
%srl.Terminator = q;
srl.Timeout = 2;
srl.ErrorFcn = {'myerr'};
isconnect = 1;
set(handles.edit9,'String','PORT: OPEN');
looper=uint8(1);
packet(1:208) = dec2bin(0,208);

% if (~isempty(com_eyepoint))
%     srl2 = serial(char(eyestr));
%     set(srl2,'BaudRate',921600,'Parity','none','StopBits',2.0,'DataBits',8);
%     srl2.Timeout = 200;
%     fopen(srl2);
%     eyep = uint32(1);
%     ui = uint32(1);
%     xxp = zeros(1,512);
%     yyp = zeros(1,512);
% end
tic
while(1)
    fopen(srl);
    while(looper)
        rec1 = fread(srl,1,'uint8');
        if(strcmp(dec2bin(rec1,8),'00001101'))
            rec2 = fread(srl,1,'uint8');
            if(strcmp(dec2bin(rec2,8),'11000101'))
                rec3 = fread(srl,1,'uint8');
                if(strcmp(dec2bin(rec3,8),'01010101'))
                    set(handles.edit9,'String','DEVICE CONNECTED');
                    looper = uint8(0);
                end
            end
        end
        pause(0.05);
    end
    looper = uint8(1);
    for ij=29:-1:1  %32-3
        rec = uint8(fread(srl,1,'uint8'));
        packet(((ij*8)-7):(ij*8)) = dec2bin(rec,8);
    end
    bert = bin2dec(packet(201:232)); %32
    num_DC = bin2dec(packet(169:200)); %32
    order = bin2dec(packet(137:168)); %32
    num_brt = bin2dec(packet(105:136)); %32
    total_brt= bin2dec(packet(53:104)); % 25:104 %80
    total_brt = total_brt + ( bin2dec(packet(25:52))*(2^52) );
    dips16 = bin2dec(packet(9:24)); %16
    dips3 = bin2dec(packet(6:8)); %3
    ovrflw = bin2dec(packet(5));
    dips1 = bin2dec(packet(4));
    if (  (ldips16~= dips16) || (ldips3~= dips3) || (ldips1~= dips1)  )
        set(handles.edit9,'String','CONFIGURATION CHANGED');
        save('dip10','dips16');
    end
    if (order ~= 100000)
        set(handles.edit9,'String','Data reception error');
        pause(2);error('Error');
    end
    if (dips16 == 0)
        bitrt = 100;
    else
        clkd=dips16*4-2;
        bitrt = 100 / clkd;
    end
    switch dips3
        case 0
            porder = '2^7-1';
        case 1
            porder = '2^15-1';
        case 2
            porder = '2^23-1';
        case 3
            porder = '2^31-1';
        otherwise
            set(handles.edit9,'String','Data reception error');
            pause(2);error('Error');
    end
    if (dips1 == 1)
        difftype = 'Differential (LVDS 3.3)';
    else
        difftype = 'Single Ended (LVTTL)';
    end
    insbert = bert / order;
    if ( insbert > 0.5 )
        insbert = 'Disconnected';
    end
    totbrt = total_brt / (num_brt*order);
    set(handles.edit2,'String',bitrt);
    set(handles.edit1,'String',difftype);
    set(handles.edit3,'String',porder);
    set(handles.edit4,'String',insbert);
    set(handles.edit6,'String',num_DC);
    set(handles.edit5,'String',num_brt);
    set(handles.edit8,'String',totbrt);
    set(handles.edit7,'String',ovrflw);
    set(handles.edit11,'String',total_brt);
    
    ldips16 = dips16;
    ldips3 = dips3;
    ldips1 = dips1;
    btimer = toc;
    set(handles.edit10,'String',btimer);
    fclose(srl);  
    pause(0.5);
%     clkd = 26;
%     if (~isempty(com_eyepoint) && (9 < clkd) && (clkd < 257))     
%             for ei=1:512
%                 erec = uint8(fread(srl2,1,'uint8'));
%                 yyp(ui) = bitshift(erec,-2);
%                 xxp(ui) = eyep;
%                 if(ui == 512)
%                     ui = 1;
%                     plot(handles.axes1,xxp,yyp,'*');
%                 else
%                     ui=ui+1;
%                 end
%                 if (eyep == 2*clkd)
%                     eyep = 1;
%                 else
%                     eyep = eyep+1;
%                 end
%             end
%         pause(0.1);
%     end
%     else
%        % pause(0.5);
%     end
end


function edit1_Callback(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit1 as text
%        str2double(get(hObject,'String')) returns contents of edit1 as a double


% --- Executes during object creation, after setting all properties.
function edit1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit2_Callback(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit2 as text
%        str2double(get(hObject,'String')) returns contents of edit2 as a double


% --- Executes during object creation, after setting all properties.
function edit2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit3_Callback(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit3 as text
%        str2double(get(hObject,'String')) returns contents of edit3 as a double


% --- Executes during object creation, after setting all properties.
function edit3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit4_Callback(hObject, eventdata, handles)
% hObject    handle to edit4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit4 as text
%        str2double(get(hObject,'String')) returns contents of edit4 as a double


% --- Executes during object creation, after setting all properties.
function edit4_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit5_Callback(hObject, eventdata, handles)
% hObject    handle to edit5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit5 as text
%        str2double(get(hObject,'String')) returns contents of edit5 as a double


% --- Executes during object creation, after setting all properties.
function edit5_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit6_Callback(hObject, eventdata, handles)
% hObject    handle to edit6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit6 as text
%        str2double(get(hObject,'String')) returns contents of edit6 as a double


% --- Executes during object creation, after setting all properties.
function edit6_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit7_Callback(hObject, eventdata, handles)
% hObject    handle to edit7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit7 as text
%        str2double(get(hObject,'String')) returns contents of edit7 as a double


% --- Executes during object creation, after setting all properties.
function edit7_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit8_Callback(hObject, eventdata, handles)
% hObject    handle to edit8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit8 as text
%        str2double(get(hObject,'String')) returns contents of edit8 as a double


% --- Executes during object creation, after setting all properties.
function edit8_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function edit9_Callback(hObject, eventdata, handles)
% hObject    handle to edit9 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit9 as text
%        str2double(get(hObject,'String')) returns contents of edit9 as a double


% --- Executes during object creation, after setting all properties.
function edit9_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit9 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


function edit10_Callback(hObject, eventdata, handles)
% hObject    handle to edit10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit10 as text
%        str2double(get(hObject,'String')) returns contents of edit10 as a double


% --- Executes during object creation, after setting all properties.
function edit10_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit11_Callback(hObject, eventdata, handles)
% hObject    handle to edit11 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit11 as text
%        str2double(get(hObject,'String')) returns contents of edit11 as a double


% --- Executes during object creation, after setting all properties.
function edit11_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit11 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

% --- Executes when user attempts to close figure1.
function figure1_CloseRequestFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global srl isconnect; %srl2;
if (isconnect == 1)
    try
        fclose(srl);
    catch
        delete(hObject);
    end
end
%fclose(srl2);
%     end
% end
% Hint: delete(hObject) closes the figure
delete(hObject);

% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
function myerr(obj,event)
global isconnect;
isconnect = 2;
disp('errrr')
error('ERR');