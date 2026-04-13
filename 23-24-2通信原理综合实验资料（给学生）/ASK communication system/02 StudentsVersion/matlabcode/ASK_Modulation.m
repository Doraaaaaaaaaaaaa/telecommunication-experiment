%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   FileName      : ASK_Modulation.m
%   Description   : ASK调制
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%       output_data = ASK_Modulation(input_data)
%   Parameter List:       
%       Output Parameter
%           output_data	  经ASK调制后的信号
%       Input Parameter
%           input_data	  输入待调制信号
%   History
%       1. Date        : 2022-2-28
%           Author      : LHX
%           Version     : 2.0
%           Modification: 第二版
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function output_data = ASK_Modulation(input_data)
%%%%%对数据不满30720的进行填充
 FRAME_LEN = 30720; %帧样点数据长度，固定30720
 input_data = [input_data,zeros(1,FRAME_LEN-length(input_data))];
t = 0:1/FRAME_LEN:1-1/FRAME_LEN;

%调制过程  
f =2048;          %载波频率2048
output_data = input_data.*exp(1i*2*pi*f*t);
