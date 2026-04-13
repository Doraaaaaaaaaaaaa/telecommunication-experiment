%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  File Name: ASK_Channelcode.m
%  Description: 汉明码与循环码的编码
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%           Channel_Bit = ASK_Channelcode(CRC_Bit,code_model,Gx,n,k)
%  Parameter List:
%      Input Parameter:
%           CRC_Bit:  加入CRC之后的比特数据
%           codemodel:选择编码方式 
%           Gx    循环码的生成多项式，[1,0,1,1]、[1,1,0,1]为（7,4）循环码优选多项式，有1位检错能力
%           n       汉明码编码的码组长度，n与k可选（12，8）或者（7，4）
%           k       汉明码编码的信息位
%      Output Parameter:
%          Channel_Bit      信道编码后数据
%   History
%       1. Date        : 2022-2-28
%           Author      : LHX
%           Version     : 2.0
%           Modification: 第二版
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Channel_Bit = ASK_Channelcode(CRC_Bit,code_model,Gx,n,k)
if code_model == 0  %0的时候使用汉明码  
    len = length(CRC_Bit);  
    len1 = floor(len/k);  %将待处理的汉明码进行分组，k个为一组
    exdata = CRC_Bit(1,len1*k+1:end);
    pre_data = zeros(1,k);  %生成长度为k的序列，为把CRC_Bit里的数取出来
    Channel_Bit = zeros(1,len1*(n));

    for i = 1:len1
        pre_data(1,1:k) =  CRC_Bit(1,(i-1)*k+1:i*k);  %CRC中每n个赋值
        if n == 12   %使用k=8 n=12的汉明码
            h = zeros(1,n);         %编码后总长
            a7 = pre_data(1);
            a6 = pre_data(2);
            a5 = pre_data(3);
            a4 = pre_data(4);
            a3 = pre_data(5);
            a2 = pre_data(6);
            a1 = pre_data(7);
            a0 = pre_data(8);
            c3 = rem(a7+a5+a3+a2,2);  
            c2 = rem(a7+a6+a4+a2+a1,2);  
            c1 = rem(a7+a6+a5+a3+a1+a0,2);  
            c0 = rem(a6+a4+a3+a0,2);  
            h =[pre_data c3 c2 c1 c0];
        elseif n == 7  % 使用k=4 n=7的汉明码 
            % pre_data(1)~pre_data(4) 依次为 a6 a5 a4 a3
            h = zeros(1,n); 
            a2 = rem(pre_data(1,1)+pre_data(1,2)+pre_data(1,3),2);  %a2 = a6+a5+a4
            a1 = rem(pre_data(1,1)+pre_data(1,2)+pre_data(1,4),2);  %a1 = a6+a5+a3
            a0 = rem(pre_data(1,1)+pre_data(1,3)+pre_data(1,4),2);  %a0 = a6+a4+a3
            h = [pre_data,a2,a1,a0];
        end
        
        Channel_Bit(1,(i-1)*(n)+1:(n)*i) = h(1,:);
    end
    Channel_Bit = [Channel_Bit exdata];
elseif code_model == 1  %循环码
    len = length(CRC_Bit);   
    L1 = floor(len/4);        %向下取整
    L2 = rem(len,4);
    reg = zeros(1,4);       
    cycle_Bit = zeros(1,7*L1+L2);  
    for i = 1:L1
        
        cycle_code(1,1:4) = CRC_Bit(1,(i-1)*4+1:i*4);  %按四个数据取
        encode = CyclicEncode(cycle_code,Gx) ;

        cycle_Bit(1,(i-1)*7+1:i*7) = encode;
        
    end
    Channel_Bit = cycle_Bit;
else
    
end
      

    
    

