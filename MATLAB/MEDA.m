function varargout = MEDA(varargin)
% MEDA MATLAB code for MEDA.fig
%      MEDA, by itself, creates a new MEDA or raises the existing
%      singleton*.
%
%      H = MEDA returns the handle to a new MEDA or the handle to
%      the existing singleton*.
%
%      MEDA('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MEDA.M with the given input arguments.
%
%      MEDA('Property','Value',...) creates a new MEDA or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before MEDA_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to MEDA_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help MEDA

% Last Modified by GUIDE v2.5 01-Jun-2016 01:28:23

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @MEDA_OpeningFcn, ...
                   'gui_OutputFcn',  @MEDA_OutputFcn, ...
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


% --- Executes just before MEDA is made visible.
function MEDA_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to MEDA (see VARARGIN)

% Choose default command line output for MEDA
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes MEDA wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = MEDA_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
global srl2 isconnect2;
isconnect2 = 0;
try
    load('dip10');
catch
    set(handles.text2,'String','CANT FIND dip10.mat. RUN MBERT FIRST');
    pause(2);
    error('ERR');
end
clkd=dips16*4-2;
list=instrhwinfo ('serial');
coms = list.AvailableSerialPorts;
%comsnumber = length(coms);
if (isempty(coms))
    set(handles.text2,'String','NOT CONNECTED, PLEASE RESTART THE PROGRAM');
    pause(2); error('ERR');
end
[A B] = system('reg query HKLM\SYSTEM\CurrentControlSet\Enum\USB /v PortName /s');
com_eyepoint = strfind(B,'VID_10C4&PID_EA60\44547891');
if (isempty(com_eyepoint))
     set(handles.text2,'String','EDA: Device Not Found');
    pause(2); error('ERR');
end
if ( clkd < 10 || clkd > 1024)
     set(handles.text2,'String','OUT OF RANGE');
    pause(2); error('ERR');
end
com_pointer = strfind(B,'COM');
for j=1:length(com_pointer)
    if (com_pointer(j) > com_eyepoint)
        i_tpt = com_pointer(j);
        eyestr = B(i_tpt:i_tpt+3);
        break
    end
end
srl2 = serial(char(eyestr));
set(srl2,'BaudRate',921600,'Parity','none','StopBits',2.0,'DataBits',8);
srl2.Timeout = 2;
isconnect2 = 1;
%disp('EDA: PORT OPEN \n')
eyep = uint32(1);
xxp = zeros(1,2048);
yyp = zeros(1,2048);
while(1)
    fopen(srl2);
    for ei=1:2048 %8192
        erec = uint8(fread(srl2,1,'uint8'));
        yyp(ei) = bitshift(erec,-2);
        xxp(ei) = eyep;             
        if (eyep == 2*clkd)
            eyep = 1;
        else
            eyep = eyep+1;
        end
    end
    plot(handles.axes1,xxp,yyp,'*');    
    axis manual;
    axis([0 (2*clkd) 0 16]);
    fclose(srl2);
    pause(0.1);
end


% --- Executes when user attempts to close figure1.
function figure1_CloseRequestFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global srl2 isconnect2;
if (isconnect2  == 1)
    fclose(srl2);
end

% Hint: delete(hObject) closes the figure
delete(hObject);
