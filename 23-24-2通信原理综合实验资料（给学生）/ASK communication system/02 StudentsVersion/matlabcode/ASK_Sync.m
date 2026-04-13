%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   FileName      : ASK_DeSync.m
%   Description   : 搜索帧头的位置
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%       out_data = ASK_DeSync(input_data,SendSig,UpSampleRate,code_model,Preamble,PreambleLen)
%   Parameter List:       
%       Output Parameter
%           output_data	  经ASK调制后的信号
%       Input Parameter
%           input_data	  滤波后信号
%           UpSampleRate  一个码元周期内样点数
%           bitLen            信源数据一帧的长度
%           n                     汉明码的码组长度
%           crc_num        CRC校验码的码长
%           code_model  信道编码方式   0代表汉明码  1代表循环码
%           Preamble      同步码
%           PreambleLen  同步码的长度
%   History
%       1. Date        : 2022-2-28
%           Author      : LHX
%           Version     : 2.0
%           Modification: 第二版
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function output_data = ASK_Sync(input_data,UpSampleRate,bitLen,n,crc_num,code_model,Preamble,PreambleLen)
%同步码转为极性码的计算
PreambleSig =Preamble*2-1; %将同步码变为极性码(1变成1，0变成-1)

%编码后比特长度计算
if code_model == 0
    if n == 12
        %len = ((bitLen+crc_num)/8)*12+PreambleLen; 
        len = mod(bitLen+crc_num,8)+floor((bitLen+crc_num)/8)*12+PreambleLen;
    else
        len = ((bitLen+crc_num)/4)*7+PreambleLen;
    end
else
    len = ((bitLen+crc_num)/4)*7+PreambleLen;
end

input_data = [input_data,input_data];            %将数据复制一份便于搜索同步码位置
corr_len = 30720;                                % 相关峰长度
RecvCorr = zeros(1,corr_len);                           %初始化相关峰
for i = 1:corr_len
    RecvCorr(i) =   abs(sum(input_data(i:UpSampleRate:i+PreambleLen*UpSampleRate-1).*PreambleSig))^2;
end
[peak,pos] = max(RecvCorr); %相关峰峰值和位置（相关峰峰值位置即帧头位置）
RecvCorr = RecvCorr/max(RecvCorr); %归一化
pos               %打印帧头位置


output_data = input_data(1,pos:pos+len*UpSampleRate-1);