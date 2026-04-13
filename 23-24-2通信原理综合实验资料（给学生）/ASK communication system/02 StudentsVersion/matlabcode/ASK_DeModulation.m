%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   FileName      : ASK_DeModulation.m
%   Description   : ASK解调
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%          data = ASK_DeModulation(input_data)
%   Parameter List:       
%       Output Parameter
%           data	           解调后信号
%       Input Parameter
%           input_data     经信道传输后的信号
%   History
%       1. Date        : 2022-3-2
%           Author      : LHX
%           Version     : 0.1 
%           Modification: 初稿
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function data = ASK_DeModulation(input_data)
 FRAME_LEN = 30720; %帧样点数据长度，固定30720
 t = 0:1/FRAME_LEN:1-1/FRAME_LEN;
 %相干解调
 f =2048;          %载波频率2048
data = input_data.*cos(2*pi*f*t); %解调后信号
end
