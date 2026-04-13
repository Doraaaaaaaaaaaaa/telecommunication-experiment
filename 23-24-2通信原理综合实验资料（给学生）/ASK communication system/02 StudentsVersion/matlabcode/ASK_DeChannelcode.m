%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  FileName: ASK_DeChannelcode.m
%  Description: 信道译码
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   Function List :
%        [output_data] = ASK_DeChannelcode(input_data,code_model,Gx,n,k)
%  Parameter List:
%     Output Parameter:
%        output_data                         信道译码后数据
%     Input Parameter:
%        input_data                      去同步码后数据
%        code_model                  信道编码方式
%        Gx                                    循环码生成多项式
%        n                                      汉明码码组长度
%        k                                      汉明码信息位长度
%   History
%       1. Date        : 2022-3-2
%           Author      : LHX
%           Version     : 2.0
%           Modification: 第二版
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [output_data] = ASK_DeChannelcode(input_data,code_model,Gx,n,k)


%% 循环码解码过程
if code_model == 1  %0代表汉明码  1代表循环码
    len = length(input_data);
    L1 = floor(len/7);
    L2 = rem(len,7); 
    
    for i = 1:L1
        
        encodeData = input_data(1,(i-1)*7+1:i*7);
        reg1 = zeros(1,4);
        %[ERRORPOS,decodeData] =CyclicDecode(encodeData,Gx);
       for j = 1:7
           reg1(1:3) = reg1(2:4); %循环移位
           reg1(4) = encodeData(j);
           if reg1(1)~=0
               reg1=xor(reg1,Gx);
           else
           end
       end
       ERRORPOS = 0;
       result = reg1(2:4);  %result 4bit数据全为0则无余数，即无误码，否者有误码。
       detect_result = sum(result(:));  %detect等于0就是无误码，非0有误码
       if detect_result == 0
           decodeData = encodeData(1,1:4);
       else
           if Gx == [1,1,0,1]
               if result == [1,0,1]
                   ERRORPOS = 4;
               elseif result == [1,1,1]
                   ERRORPOS = 3;
               elseif result == [1,1,0]
                   ERRORPOS = 1;
               elseif result == [0,1,1]
                   ERRORPOS = 2;
               elseif result == [1,0,0]
                   ERRORPOS = 5;
               elseif result == [0,1,0]
                   ERRORPOS = 6;
               elseif result == [0,0,1]  
                   ERRORPOS = 7;
               else
               end
           elseif Gx == [1,0,1,1]
               if result == [0,1,1]
                   ERRORPOS = 4;
               elseif result == [1,1,0]
                   ERRORPOS = 3;
               elseif result == [1,0,1]
                   ERRORPOS = 1;
               elseif result == [1,1,1]
                   ERRORPOS = 2;
               elseif result == [1,0,0]
                   ERRORPOS = 5;
               elseif result == [0,1,0]
                   ERRORPOS = 6;
               elseif result == [0,0,1]
                   ERRORPOS = 7;
               else
               end
           else % Gx ==[1,0,0,1]和[1,1,1,1] 生成多项式为非优选多项式，不能对误码进行校验
           end
           if ERRORPOS~=0
               encodeData(1,ERRORPOS) =~ encodeData(1,ERRORPOS);
           end
           decodeData = encodeData(1,1:4);
       end
       output_data(1,(i-1)*4+1:i*4) =decodeData;
    end
end

%% 汉明码解码过程

if code_model ==0
    len = length(input_data);
    len1 =floor (len/(n));
    exdata = input_data(1,len1*(n)+1:end);
    Hm_data = zeros(1,n);
    for i = 1:len1
        Hm_data(1,:) = input_data(1,(i-1)*(n)+1:i*(n));
        h = zeros(1,k);
        if k==8 % 汉明码(12,8)
            U11 = Hm_data(1);U10 = Hm_data(2);U9 = Hm_data(3);U8 = Hm_data(4);
            U7 = Hm_data(5);U6 = Hm_data(6);U5 = Hm_data(7);U4 = Hm_data(8);
            U3 = Hm_data(9);U2 = Hm_data(10);U1 = Hm_data(11);U0 = Hm_data(12);
            
            S3 = rem(U11+U9+U7+U6+U3,2);
            S2 = rem(U11+U10+U8+U6+U5+U2,2);
            S1 = rem(U11+U10+U9+U7+U5+U4+U1,2);
            S0 = rem(U10+U8+U7+U4+U0,2);
            ERR_INDEX  = -1;    % 错误位置，初始化为-1
            S = S3*8+S2*4+S1*2+S0*1;
            if S == 0       % 0000
                ERR_INDEX = -1;% 无错误
            elseif S == 1    % 0001
                ERR_INDEX = 0;
                U0 = ~U0;
            elseif S == 2    % 0010
                ERR_INDEX = 1;
                U1 = ~U1;
            elseif S == 4    % 0100
                ERR_INDEX = 2;
                U2 = ~U2;
            elseif S == 8    % 1000
                ERR_INDEX = 3;
                U3 = ~U3;
            elseif S == 3    % 0011
                ERR_INDEX = 4;
                U4 = ~U4;
            elseif S == 6    % 0110
                ERR_INDEX = 5;
                U5 = ~U5;
            elseif S == 12    % 1100
                ERR_INDEX = 6;
                U6 = ~U6;
            elseif S == 11    % 1011
                ERR_INDEX = 7;
                U7 = ~U7;
            elseif S == 5    % 0101
                ERR_INDEX = 8;
                U8 = ~U8;
            elseif S == 10    % 1010
                ERR_INDEX = 9;
                U9 = ~U9;
            elseif S == 7    % 0111
                ERR_INDEX = 10;
                U10 = ~U10;
            elseif S == 14    % 1110
                ERR_INDEX = 11;
                U11 = ~U11;
            else
                ERR_INDEX = -1;
            end 
            Hm_data = [U11,U10,U9,U8,U7,U6,U5,U4,U3,U2,U1,U0];
            h(1,:) = Hm_data(1,1:8);
        end
        if k ==4
            S1 = rem(Hm_data(1,1)+Hm_data(1,2)+Hm_data(1,3)+Hm_data(1,5),2); %
            S2 = rem(Hm_data(1,1)+Hm_data(1,2)+Hm_data(1,4)+Hm_data(1,6),2);
            S3 = rem(Hm_data(1,1)+Hm_data(1,3)+Hm_data(1,4)+Hm_data(1,7),2);
            S = [S1,S2,S3];
            if S == [0,0,1]
                Hm_data(1,7) = 1-Hm_data(1,7);
            elseif S == [0,1,0]
                Hm_data(1,6) = 1-Hm_data(1,6);
            elseif S == [1,0,0]
                Hm_data(1,5) = 1-Hm_data(1,5);    
            elseif S == [0,1,1]
                Hm_data(1,4) = 1-Hm_data(1,4); 
            elseif S == [1,0,1]
                Hm_data(1,3) = 1-Hm_data(1,3);
            elseif S == [1,1,0]
                Hm_data(1,2) = 1-Hm_data(1,2); 
            elseif S == [1,1,1]
                Hm_data(1,1) = 1-Hm_data(1,1); 
            end 
            h(1,:) = Hm_data(1,1:4);
        end
        output_data(1,(i-1)*k+1:i*k) = h(1,:);
    end
    output_data = [output_data exdata];
end
        
        
                  