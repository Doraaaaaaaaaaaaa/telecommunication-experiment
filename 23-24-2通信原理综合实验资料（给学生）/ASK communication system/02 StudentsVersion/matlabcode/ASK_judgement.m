%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   FileName      : ASK_judgement.m
%   Description   : 抽样判决
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%       judge_data = ASK_judgement(input_data,UpSampleRate)
%   Parameter List:       
%       Output Parameter
%           judge_data	       抽样判决后数据
%       Input Parameter
%           input_data	         帧同步后信号
%           UpSampleRate  一个码元周期内样点数
%   History
%       1. Date        : 2022-2-28
%           Author      : LHX
%           Version     : 2.0
%           Modification: 第二版
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function judge_data = ASK_judgement(input_data,UpSampleRate)

down_data = input_data(1,1:UpSampleRate:end);  %从同步后的数据开始抽样

judge_data = zeros(1,length(down_data));  %初始化
for i = 1:length(down_data)
    if abs(down_data(i))>=0.5*max(abs(down_data)) ;     %判决
        judge_data(i) = 1; 
    else        
    end
end

end