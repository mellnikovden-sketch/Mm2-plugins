local m = {
    [59] = table.pack,
    rH = function(self, dest, offset, ...)
        local h = table.pack(...)
        table.move(h, 1, h.n, offset + 1, dest)
    end,
    qH = function(self, dest, offset, pack)
        for h = 1, pack.n, 1 do
            dest[offset + h] = pack[h]
        end
        dest.n = offset + pack.n
    end
};

local D={cache={}};
D.load=function(j)if not(D.cache[j])then
    local h,b=D.cache,{};
    b.c,h[j]=D[j](),b;
end;
return D.cache[j].c;
end;
D.a=function()local j=getgenv();
local h=rawget(j,"\0sh");
local b;
if type(h)~="table"then h={fields={},detours={}};
rawset(j,"\0sh",h);
b=h;
else
    b=h;
end;
local j=cloneref and cloneref(game:GetService("RunService"))or game:GetService("RunService");
local h=hookfunction or replaceclosure;
local K,S,o=restorefunction or restorefunc,isreadonly,setreadonly;
local function t(G)if type(o)~="function"then return false;
elseif  type(S)~="function"then return false;
end;
local i,Y=pcall(S,G);
if i then
    if not(Y)then
        return false;
    end;
else
    return false;
end;
return pcall(o,G,false);
end;
local function S(G,i)if i then
    pcall(o,G,true);
end;
end;
local function o(G,i,Y)local O,T=t(G),pcall(function()G[i]=Y;
end);
S(G,O);
return T;
end;
local S,t,G,i,Y,O={},{},{},{},{},true;
local T,x={shared=b,takeover=function()local p=b.unload;
b.unload=nil;
if type(p)=="function"then pcall(p);
end;
end,publish=function(p)b.unload=p;
end,adopt=function(p)if p then
    S[#S+1]=p;
end;
return p;
end,connect=function(p,A)local M=p:Connect(A);
S[#S+1]=M;
return M;
end,bind=function(p,A)local M="\0"..tostring(math.random(10000000,90000000));
j:BindToRenderStep(M,p,A);
t[#t+1]=M;
return M;
end,own=function(p)G[#G+1]=p;
return p;
end,spawn=function(p,...)local A=task.spawn(p,...);
i[#i+1]=A;
return A;
end,teardown=function(p)Y[#Y+1]=p;
return p;
end,field=function(p,A,M)local a,B=b.fields[p];
if a then
    B=a;
else
    a={};
    b.fields[p]=a;
    B=a;
end;
local a,N=B[A];
if a==nil then
    a=p[A];
    if a==nil then
        return nil;
    end;
    B[A]=a;
    N=a;
else
    N=a;
end;
local a=M(N);
if type(a)~="function"then return N;
end;
if not(o(p,A,a))then
    B[A]=nil;
    return N;
end;
Y[#Y+1]=function()if p[A]==a then
    o(p,A,N);
end;
B[A]=nil;
end;
return N;
end,detour=function(o,p)if type(h)~="function"then return nil;
elseif  type(o)~="function"then return nil;
end;
local A=b.detours[o];
if A then
    return A;
end;
local A,M=pcall(h,o,p);
if A then
    if type(M)~="function"then return nil;
end;
else
    return nil;
end;
b.detours[o]=M;
Y[#Y+1]=function()if type(K)~="function"then pcall(h,o,M);
elseif  not(pcall(K,o))then
    pcall(h,o,M);
end;
b.detours[o]=nil;
end;
return M;
end
},getupvalues or debug and debug.getupvalues;
local h=setupvalue or debug and debug.setupvalue;
T.upvalue=function(K,o,p)if type(x)~="function"then return false;
elseif  type(h)~="function"then return false;
end;
local A,M=pcall(x,K);
if A then
    if type(M)~="table"then return false;
end;
else
    return false;
end;
local A=M[o];
if not(pcall(h,K,o,p))then
    return false;
end;
Y[#Y+1]=function()local M,a=pcall(x,K);
if M then
    if type(a)=="table"then if a[o]==p then
        pcall(h,K,o,A);
    end;
end;
end;
end;
return true;
end;
T.alive=function()local h=O;
return h;
end;
T.release=function()if not(O)then
    return;
end;
O=false;
for h=#Y,1,-1 do
    pcall(Y[h]);
    Y[h]=nil;
end;
for h=#t,1,-1 do
    pcall(j.UnbindFromRenderStep,j,t[h]);
    t[h]=nil;
end;
for j=#S,1,-1 do
    local h=S[j];
    S[j]=nil;
    if typeof(h)=="RBXScriptConnection"then pcall(h.Disconnect,h);
elseif  type(h)=="function"then pcall(h);
elseif  type(h)=="table"then if type(h.Disconnect)=="function"then pcall(h.Disconnect,h);
end;
end;
end;
for j=#i,1,-1 do
    pcall(task.cancel,i[j]);
    i[j]=nil;
end;
for j=#G,1,-1 do
    local h=G[j];
    G[j]=nil;
    pcall(h.Destroy,h);
end;
b.unload=nil;
end;
return T;
end;
D.b=function()local j=cloneref or function(h)return h;
end;
local h,b=getgenv(),{};
b.players=game:GetService("Players");
b.run=j(game:GetService("RunService"));
b.input=j(game:GetService("UserInputService"));
b.storage=j(game:GetService("ReplicatedStorage"));
b.lighting=j(game:GetService("Lighting"));
b.workspace=j(game:GetService("Workspace"));
b.collection=j(game:GetService("CollectionService"));
b.guiservice=j(game:GetService("GuiService"));
b.http=j(game:GetService("HttpService"));
b.stats=j(game:GetService("Stats"));
b.tween=j(game:GetService("TweenService"));
b.sounds=j(game:GetService("SoundService"));
b.content=j(game:GetService("ContentProvider"));
b.assets=j(game:GetService("AssetService"));
b.debris=j(game:GetService("Debris"));
b.keyframes=j(game:GetService("KeyframeSequenceProvider"));
b.clips=j(game:GetService("AnimationClipProvider"));
b.lp=b.players.LocalPlayer;
b.hook=hookfunction or replaceclosure;
b.newc=newcclosure or function(K)return K;
end;
b.getups=getupvalues or debug and debug.getupvalues;
b.setup=setupvalue or debug and debug.setupvalue;
b.info=debug and(debug.info or debug.getinfo);
b.custom_asset=getcustomasset;
local K=getthreadidentity or getidentity;
local S=setthreadidentity or setidentity;
b.identity=(function()if type(K)~="function"then return nil;
end;
local o,t=pcall(K);
if o then
    if type(t)=="number"then return t;
end;
end;
return nil;
end)();
b.reclaim=function()if type(S)=="function"then if b.identity then
    pcall(S,b.identity);
end;
end;
end;
b.elevate=function(o,t,G,i,Y)if type(S)~="function"then return pcall(o,t,G,i,Y);
end;
local O;
if type(K)=="function"then local T,x=pcall(K);
O=if T then
    if type(x)=="number"then x
else
    O
else
    O;
else
end;
pcall(S,b.identity or 8);
task.spawn(pcall,o,t,G,i,Y);
if O then
    pcall(S,O);
end;
end;
b.plain=function(o,...)if type(S)~="function"then return pcall(o,...);
end;
local t=b.identity;
if type(K)=="function"then local G,i=pcall(K);
t=if G then
    if type(i)=="number"then i
else
    t
else
    t;
else
end;
pcall(S,2);
local K=table.pack(pcall(o,...));
if t then
    pcall(S,t);
end;
return table.unpack(K,1,K.n);
end;
b.host=(function()if type(gethui)=="function"then local K,S=pcall(gethui);
if K then
    if typeof(S)=="Instance"then return j(S);
end;
end;
end;
local K,S=pcall(game.GetService,game,"CoreGui");
if K then
    if typeof(S)=="Instance"then return j(S);
end;
end;
return b.lp:FindFirstChildOfClass("PlayerGui");
end)();
b.screen=function(j)local K=Instance.new("ScreenGui");
K.IgnoreGuiInset=true;
K.ResetOnSpawn=false;
K.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;
K.DisplayOrder=j or 0;
j=pcall(function()K.Parent=b.host;
end);
if j then
else
    local S=b.lp:FindFirstChildOfClass("PlayerGui");
    j=S~=nil and pcall(function()K.Parent=S;
end);
end;
if j then
    if not(K.Parent)then
        K:Destroy();
        return nil;
    end;
else
    K:Destroy();
    return nil;
end;
return K;
end;
b.weak=function()return setmetatable({},{__mode="k"});
end;
b.module=function(j,...)local K=j or b.storage;
for j=1,select("#",...),1 do
    K=K:FindFirstChild((select(j,...)));
    if not(K)then
        return nil;
    end;
end;
if not(K:IsA("ModuleScript"))then
    return nil;
end;
local j,S=pcall(require,K);
if j then
    return S;
end;
return nil;
end;
b.drawmask=function()local j=rawget(h,"shitaro_drawmask");
if type(j)=="table"then return j;
end;
return nil;
end;
return b;
end;
D.c=function()local j=bit32.band;
local h=bit32.bxor;
local b=bit32.bnot;
local K=bit32.rrotate;
local S=bit32.rshift;
local o=string.char;
local t=string.byte;
local G=string.rep;
local i=string.sub;
local Y=string.gsub;
local O=string.format;
local T=table.concat;
local x=table.create;
local p=math.floor;
local A,M=request or syn and syn.request or http and http.request or fluxus and fluxus.request or http_request,{1116352408,1899447441,3049323471,3921009573,961987163,1508970993,2453635748,2870763221,3624381080,310598401,607225278,1426881987,1925078388,2162078206,2614888103,3248222580,3835390401,4022224774,264347078,604807628,770255983,1249150122,1555081692,1996064986,2554220882,2821834349,2952996808,3210313671,3336571891,3584528711,113926993,338241895,666307205,773529912,1294757372,1396182291,1695183700,1986661051,2177026350,2456956037,2730485921,2820302411,3259730800,3345764771,3516065817,3600352804,4094571909,275423344,430227734,506948616,659060556,883997877,958139571,1322822218,1537002063,1747873779,1955562222,2024104815,2227730452,2361852424,2428436474,2756734187,3204031479,3329325298};
local a=x(64,0);
local function B(N)return o(p(N/16777216)%256,p(N/65536)%256,p(N/256)%256,N%256);
end;
local function N(I)local R=#I;
local n,E=R*8%4294967296,p(R*8/4294967296);
I..="\128"..G("\0",(56-(R+1)%64)%64)..B(E)..B(n);
local d,w,P,r,L,Z,X,q=1779033703,3144134277,1013904242,2773480762,1359893119,2600822924,528734635,1541459225;
for U=1,#I,64 do
    for z=0,15,1 do
        R=U+z*4;
        a[z+1]=t(I,R)*16777216+t(I,R+1)*65536+t(I,R+2)*256+t(I,R+3);
    end;
    for I=17,64,1 do
        U,n=a[I-15],a[I-2];
        local R,z=h(K(U,7),K(U,18),S(U,3)),h(K(n,17),K(n,19),S(n,10));
        a[I]=(a[I-16]+R+a[I-7]+z)%4294967296;
    end;
    local S,I,R,n,z,J,y,f=L,Z,X,q,d,w,P,r;
    for k=1,64,1 do
        E,U=h(K(S,6),K(S,11),K(S,25)),h(j(S,I),j(b(S),R));
        local b,g=(n+E+U+M[k]+a[k])%4294967296,(h(K(z,2),K(z,13),K(z,22))+h(j(z,J),j(z,y),j(J,y)))%4294967296;
        S,n,z,f,I,R,J,y=(f+b)%4294967296,R,(b+g)%4294967296,y,S,I,z,J;
    end;
    d,w,P,r,L,Z,X,q=(d+z)%4294967296,(w+J)%4294967296,(P+y)%4294967296,(r+f)%4294967296,(L+S)%4294967296,(Z+I)%4294967296,(X+R)%4294967296,(q+n)%4294967296;
end;
return B(d)..B(w)..B(P)..B(r)..B(L)..B(Z)..B(X)..B(q);
end;
local j=x(64,"");
local b=x(64,"");
local function K(S,M)S=if#S>64 then
    N(S)
else
    S;
    S=if#S<64 then
        S..G("\0",64-#S)
    else
        S;
        for a=1,64,1 do
            local B=t(S,a);
            j[a]=o(h(B,92));
            b[a]=o(h(B,54));
        end;
        return N(T(j)..N(T(b)..M));
    end;
    local j={};
    for b=1,64,1 do
        j[i("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",b,b)]=b-1;
    end;
    local function b(S)local M,a={},0;
    for B=1,#S,3 do
        local I,R,n=t(S,B),t(S,B+1),t(S,B+2);
        B=I*65536+(R or 0)*256+(n or 0);
        local S,E=p(B/262144)+1,p(B/4096)%64+1;
        a+=1;
        M[a]=i("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",S,S);
        a+=1;
        M[a]=i("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",E,E);
        if R then
            I=p(B/64)%64+1;
            a+=1;
            M[a]=i("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",I,I);
        else
        end;
        if n then
            S=B%64+1;
            a+=1;
            M[a]=i("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",S,S);
        else
        end;
    end;
    return T(M);
end;
local function S(M)M=Y(Y(Y(M,"-","+"),"_","/"),"[^A-Za-z0-9+/=]","");
M..=G("=",(4-#M%4)%4);
local G,a={},0;
for B=1,#M,4 do
    local I,R=i(M,B+2,B+2),i(M,B+3,B+3);
    local n=(j[i(M,B,B)]or 0)*262144+(j[i(M,B+1,B+1)]or 0)*4096+(j[I]or 0)*64+(j[R]or 0);
    a+=1;
    G[a]=o(p(n/65536)%256);
    if I~="="then a+=1;
    G[a]=o(p(n/256)%256);
else
end;
if R~="="then a+=1;
G[a]=o(n%256);
else
end;
end;
return T(G);
end;
local j=Y("02d417c2bd7b033a00d3c4e9fda43fc56761f68f516cf68a68a6110f2cb99e49","..",function(G)return o(tonumber(G,16));
end);
local G=Random.new(os.time()+p(os.clock()*1000000)%2147483647);
local function i()local M=x(16);
for a=1,16,1 do
    M[a]=o(G:NextInteger(0,255));
end;
return T(M);
end;
local function G(M)local a=x(8);
for x=8,1,-1 do
    a[x]=o(M%256);
    M=p(M/256);
end;
return T(a);
end;
local function x(p)return(Y(p,"[^%w%-%._~/]",function(p)return O("%%%02X",t(p));
end));
end;
local p=bit32.lshift;
local M=bit32.rshift;
local a=bit32.band;
local function B(I)local function R(n)local E,d,w,P=t(I,n,n+3);
return P*16777216+w*65536+d*256+E;
end;
local I=R(1);
local n=R(5);
local E=R(9);
local d=R(13);
local R,w,P,r;
if I==0 and n==0 and E==0 and d==0 then
    I,n,E,d=2654435769,608135816,3084996962,2246822507;
    R,w,P,r=I,n,E,d;
else
    R,w,P,r=I,n,E,d;
end;
local function I()local n=h(R,p(R,11));
n,R,w,P=h(n,M(n,8)),w,P,r;
local p=h(h(r,M(r,19)),n);
r=p;
return p;
end;
return I;
end;
local function p(I,R)local n,E=B(K(j,"SHITARO-ASSET-MASK-v1\0"..R)),#I;
if buffer and buffer.fromstring then
    local B,d=buffer.fromstring(I),0;
    while d+4<=E do
        buffer.writeu32(B,d,h(buffer.readu32(B,d),n()));
        d+=4;
    end;
    if d<E then
        local w,P=n(),0;
        while d+P<E do
            buffer.writeu8(B,d+P,h(buffer.readu8(B,d+P),a(M(w,P*8),255)));
            P+=1;
        end;
    end;
    return buffer.tostring(B);
end;
local B,d,w={},1,0;
while d<=E do
    R=n();
    for n=0,3,1 do
        if d+n<=E then
            w+=1;
            B[w]=o(h(t(I,d+n),a(M(R,n*8),255)));
        else
        end;
    end;
    d=d+4;
end;
return T(B);
end;
local function h(o,T,M,a)if not(A)then
    return nil;
end;
local B,I=i(),G(os.time());
local i={["X-Shitaro-Token"]=b(B..I..K(j,"SHITARO-"..T.."-REQ-v1\0"..M.."\0"..B.."\0"..I)),Accept="*/*",["Cache-Control"]="no-cache"};
if a then
    i["Content-Type"]="application/json";
end;
local b,R=pcall(A,{Url=o,Method=a and"POST"or"GET",Headers=i,Body=a});
if b then
    if type(R)~="table"then return nil;
end;
else
    return nil;
end;
if R.StatusCode~=200 then
    return nil,nil,R.StatusCode;
end;
a=R.Body;
if type(a)~="string"then return nil;
elseif #a==0 then
    return nil;
end;
i=R.Headers or{};
I=i["X-Shitaro-Sig"]or i["x-shitaro-sig"];
if I then
    if I==""then return nil;
end;
else
    return nil;
end;
o=K(j,"SHITARO-"..T.."-RESP-v1\0"..M.."\0"..B.."\0"..G(#a)..a);
if S(I)~=o then
    return nil;
end;
return a,B;
end;
local function j(b)return(Y(b,".",function(b)return O("%02x",t(b));
end));
end;
return{library=function(b)for K=1,3,1 do
    K=h("https://shitaro.lol/api/library/"..x(b),"LIB",b);
    if type(K)=="string"then if#K>0 then
        return K;
    end;
end;
task.wait(0.5);
end;
return nil;
end,asset=function(b)local K,S=h("https://shitaro.lol/api/assets/"..x(b),"ASSET",b);
if type(K)~="string"then return nil;
elseif #K==0 then
    return nil;
end;
return p(K,S);
end,share_put=function(b)local K,S,S=h("https://shitaro.lol/api/share","CFGPUT",j(N(b)),b);
if type(K)~="string"then return nil,S;
end;
S=string.match(K,"\"code\"%s*:%s*\"([%w%-]+)\"");
if not S then
    return nil,0;
end;
return S;
end,share_get=function(j)j=string.upper(Y(j,"[^%w%-]",""));
if#j<4 then
    return nil,404;
elseif #j>16 then
    return nil,404;
end;
local b,K,K=h("https://shitaro.lol/api/share/"..j,"CFGGET",j);
if type(b)~="string"then return nil,K;
end;
return b;
end
};
end;
D.d=function()local j={};
j[1]=function(h)return cloneref(game:GetService(h));
end;
j[8]={};
j[9]=(j[1]("Players"));
m:rH(j[8],0,j[9]);
m:qH(j[8],1,m[59](j[1]("RunService")));
j[2],j[3]=j[8][1],j[8][2];
j[10]={};
m:qH(j[10],0,m[59](j[1]("UserInputService")));
j[4]=j[10][1];
j[11]={};
m:qH(j[11],0,m[59](j[1]("TweenService")));
j[5]=j[11][1];
j[12]={};
m:qH(j[12],0,m[59](j[1]("HttpService")));
j[6]=j[12][1];
j[13]={};
m:qH(j[13],0,m[59](j[1]("GuiService")));
j[7]=j[13][1];
local h=j[1]("ReplicatedStorage");
local b=j[1]("Lighting");
local K=j[1]("Stats");
local S,o,t,G,i,Y,O,T,x=j[2].LocalPlayer,j[3],j[4],j[5],j[6],j[7],h,b,K;
local h=S;
local b=Color3.fromRGB;
local K=Color3.fromHSV;
local S=Color3.new;
local p=UDim2.new;
local A=UDim2.fromOffset;
local M=UDim2.fromScale;
local a=UDim.new;
local B=Vector2.new;
local N=ColorSequence.new;
local I=ColorSequenceKeypoint.new;
local R=NumberSequence.new;
local n=NumberSequenceKeypoint.new;
local E=math.clamp;
local d=math.floor;
local w=math.max;
local P=math.min;
local r=math.abs;
local L=string.format;
local Z=string.sub;
local X=string.upper;
local q=string.lower;
local U=string.gsub;
local z=string.match;
local J=string.find;
local y=table.find;
local f=table.remove;
local k=table.clear;
local g=table.concat;
local Q=table.sort;
local c=table.clone;
local H=task.spawn;
local _=task.delay;
local s=task.defer;
local F=Enum.TextXAlignment;
local v=Enum.AutomaticSize.X;
local u=Enum.AutomaticSize.Y;
local V=Enum.AutomaticSize.XY;
local e=Enum.AutomaticSize.None;
local l=Enum.HorizontalAlignment;
local C=Enum.VerticalAlignment;
local W=Enum.TextTruncate.AtEnd;
local mF=Enum.UserInputType.MouseButton1;
local DF=Enum.UserInputType.MouseButton2;
local jF=Enum.UserInputType.MouseButton3;
local hF=Enum.UserInputType.MouseMovement;
local bF=Enum.UserInputType.Touch;
local KF=Enum.UserInputState.End;
local SF=Enum.KeyCode.Unknown;
local oF=Enum.PlaybackState.Completed;
local tF=Enum.EasingStyle.Quint;
local GF=Enum.EasingStyle.Quad;
local iF=Enum.EasingStyle.Sine;
local YF=S(1,1,1);
local OF=S(0,0,0);
local TF,xF,pF,AF=getgenv(),base64encode,base64decode,{};
AF.__index=AF;
AF.new=function()return setmetatable({},AF);
end;
AF.add=function(MF,aF)MF[#MF+1]=aF;
return aF;
end;
AF.clean=function(MF)for aF=#MF,1,-1 do
    local BF=MF[aF];
    MF[aF]=nil;
    aF=typeof(BF);
    if aF=="RBXScriptConnection"then BF:Disconnect();
elseif  aF=="Instance"then BF:Destroy();
elseif  aF=="function"then pcall(BF);
elseif  aF=="thread"then pcall(task.cancel,BF);
elseif  aF=="table"then if type(BF.destroy)=="function"then BF:destroy();
elseif  type(BF.clean)=="function"then BF:clean();
end;
end;
end;
end;
local function MF(aF,BF,NF)local IF=aF:Connect(BF);
if NF then
    NF[#NF+1]=IF;
end;
return IF;
end;
local function aF(BF)local NF,IF=pcall(i.JSONEncode,i,BF);
return NF and IF or nil;
end;
local function BF(NF)if type(NF)~="string"then return nil;
elseif  NF==""then return nil;
end;
local IF,RF=pcall(i.JSONDecode,i,NF);
if IF then
    if type(RF)=="table"then return RF;
end;
end;
return nil;
end;
local NF={dir=function(IF)local RF,nF=pcall(isfolder,IF);
if RF then
    if not(nF)then
        pcall(makefolder,IF);
    end;
end;
end,has=function(IF)local RF,nF=pcall(isfile,IF);
return RF and nF==true;
end
};
NF.read=function(IF)if NF.has(IF)then
    local RF,nF=pcall(readfile,IF);
    if RF then
        return nF;
    end;
end;
return nil;
end;
NF.write=function(IF,RF)return(pcall(writefile,IF,RF));
end;
NF.del=function(IF)if NF.has(IF)then
    pcall(delfile,IF);
end;
end;
NF.list=function(IF)local RF,nF=pcall(isfolder,IF);
if RF then
    if nF then
        local RF,nF=pcall(listfiles,IF);
        if RF then
            if type(nF)=="table"then return nF;
        end;
    end;
end;
end;
return{};
end;
local IF,RF;
do
    local function nF(EF)local dF,wF=pcall(request,{Url=EF,Method="GET"});
    if dF then
        if type(wF)=="table"then if wF.StatusCode==200 then
            if type(wF.Body)=="string"then return wF.Body;
        end;
    end;
end;
end;
return nil;
end;
IF=function(EF)local dF,wF=pcall(getcustomasset,EF);
if dF then
    if type(wF)=="string"then return wF;
end;
end;
return nil;
end;
local function EF(dF,wF,PF)if not(NF.has(dF))then
    local rF=nF(wF);
    if rF then
        if#rF<(PF or 1)then
            return nil;
        elseif  not(NF.write(dF,rF))then
            return nil;
        end;
    else
        return nil;
    end;
end;
return IF(dF);
end;
RF=EF;
end;
local nF,EF={};
do
    local dF=bit32.band;
    local wF=bit32.bxor;
    local PF=bit32.rshift;
    local rF=buffer.create;
    local LF=buffer.writeu8;
    local ZF=buffer.readu8;
    local XF=buffer.copy;
    local qF=buffer.tostring;
    local UF=math.exp;
    local zF=math.sqrt;
    local JF,yF=string.byte,{};
    for fF=0,255,1 do
        j[1]=fF;
        for kF=1,8,1 do
            j[1]=if dF(j[1],1)==1 then
                wF(3988292384,PF(j[1],1))
            else
                PF(j[1],1);
            end;
            yF[fF]=j[1];
        end;
        local function fF(kF,gF,QF)local cF=4294967295;
        for HF=gF,gF+QF-1,1 do
            cF=wF(yF[dF(wF(cF,ZF(kF,HF)),255)],PF(cF,8));
        end;
        return wF(cF,4294967295);
    end;
    local function yF(kF,gF,QF)LF(kF,gF,dF(PF(QF,24),255));
    LF(kF,gF+1,dF(PF(QF,16),255));
    LF(kF,gF+2,dF(PF(QF,8),255));
    LF(kF,gF+3,dF(QF,255));
end;
local kF={137,80,78,71,13,10,26,10};
local function gF(QF,cF,HF)local _F=QF*4+1;
local sF=_F*cF;
local FF=rF(sF);
for vF=0,cF-1,1 do
    local uF=vF*_F;
    LF(FF,uF,0);
    for _F=0,QF-1,1 do
        local VF,eF,lF,CF=HF(_F,vF);
        local vF=uF+1+_F*4;
        LF(FF,vF,VF);
        LF(FF,vF+1,eF);
        LF(FF,vF+2,lF);
        LF(FF,vF+3,CF);
    end;
end;
local _F=math.ceil(sF/65535);
HF=2+sF+_F*5+4;
local vF=rF(45+HF+12);
for rF=1,8,1 do
    LF(vF,rF-1,kF[rF]);
end;
local rF=8;
local function kF(uF,VF,eF)yF(vF,rF,VF);
for lF=1,4,1 do
    LF(vF,rF+3+lF,JF(uF,lF));
end;
eF(rF+8);
yF(vF,rF+8+VF,fF(vF,rF+4,VF+4));
eF=rF;
rF=eF+(12+VF);
end;
kF("IHDR",13,function(rF)yF(vF,rF,QF);
yF(vF,rF+4,cF);
LF(vF,rF+8,8);
LF(vF,rF+9,6);
LF(vF,rF+10,0);
LF(vF,rF+11,0);
LF(vF,rF+12,0);
end);
kF("IDAT",HF,function(rF)LF(vF,rF,120);
LF(vF,rF+1,1);
local JF,fF,QF=rF+2,1,0;
for cF=0,_F-1,1 do
    rF=cF*65535;
    local HF=P(65535,sF-rF);
    local sF=wF(HF,65535);
    LF(vF,JF,cF==_F-1 and 1 or 0);
    LF(vF,JF+1,dF(HF,255));
    LF(vF,JF+2,PF(HF,8));
    LF(vF,JF+3,dF(sF,255));
    LF(vF,JF+4,PF(sF,8));
    XF(vF,JF+5,FF,rF,HF);
    for dF=rF,rF+HF-1,1 do
        fF=(fF+ZF(FF,dF))%65521;
        QF=(QF+fF)%65521;
    end;
    JF=JF+(5+HF);
end;
yF(vF,JF,QF*65536+fF);
end);
kF("IEND",0,function()end);
return qF(vF);
end;
local function dF(wF,PF,rF,LF,ZF)local XF,qF=r(wF)-rF+ZF,r(PF)-LF+ZF;
LF,wF=w(XF,0),w(qF,0);
return zF(LF*LF+wF*wF)+P(w(XF,qF),0)-ZF;
end;
local function wF(PF,rF,LF,ZF,XF,qF,zF)return{w=PF,h=rF,v=2,px=function(JF,yF)local fF=dF(JF+0.5-PF/2,yF+0.5-rF/2,LF,ZF,XF);
if fF<=-1.25 then
    return 0,0,0,0;
elseif  fF>=qF then
    return 0,0,0,0;
end;
yF,JF=1-w(fF,0)/qF,fF<0 and(fF+1.25)/1.25 or 1;
return 0,0,0,d(255*zF*yF*yF*JF+0.5);
end
};
end;
local PF={};
PF.pshadow=wF(63,61,17.5,16.5,16.5,14,0.42);
PF.bshadow=wF(52,52,12,12,10,14,0.42);
PF.shadow={w=96,h=96,px=function(wF,rF)local LF=dF(wF+0.5-48,rF+0.5-48,20,20,12);
if LF<=0 then
    return 0,0,0,0;
end;
return 0,0,0,d(127.5*UF(-3.4*LF/28)+0.5);
end
};
PF.checker={w=2,h=2,px=function(dF,wF)local rF=(dF+wF)%2==0 and 206 or 146;
return rF,rF,rF,255;
end
};
local function dF(wF)for rF,LF in next,PF,nil do
    local PF=wF.."/"..rF.."_v"..(LF.v or 1)..".png";
    if not(NF.has(PF))then
        local wF,ZF=pcall(gF,LF.w,LF.h,LF.px);
        if wF then
            NF.write(PF,ZF);
        end;
    end;
    nF[rF]=IF(PF);
end;
end;
EF=dF;
end;
local function dF(wF,PF)local rF=L("#%02x%02x%02x",d(wF.R*255+0.5),d(wF.G*255+0.5),d(wF.B*255+0.5));
return if PF then
    rF..L("%02x",d(PF*255+0.5))
else
    rF;
end;
local function wF(PF)if type(PF)~="string"then return nil;
end;
PF=U(PF,"[^%x]","");
local rF=#PF;
if rF~=6 then
    if rF~=8 then
        return nil;
    end;
end;
return b(tonumber(Z(PF,1,2),16),tonumber(Z(PF,3,4),16),(tonumber(Z(PF,5,6),16))),rF==8 and tonumber(Z(PF,7,8),16)/255 or 1;
end;
local PF,rF;
do
    local function LF(ZF)return(U(U(U(tostring(ZF),"&","&amp;"),"<","&lt;"),">","&gt;"));
end;
local function ZF(XF,qF)return(U(LF(XF),"{(.-)}",function(LF)return L("<font color=\"%s\">%s</font>",dF(qF),LF);
end));
end;
local LF={Insert="INS",Delete="DEL",Home="HOME",End="END",PageUp="PGUP",PageDown="PGDN",LeftShift="LSHIFT",RightShift="RSHIFT",LeftControl="LCTRL",RightControl="RCTRL",LeftAlt="LALT",RightAlt="RALT",LeftSuper="LWIN",RightSuper="RWIN",CapsLock="CAPS",Backspace="BKSP",Return="ENTER",Space="SPACE",Tab="TAB",Escape="ESC",MouseButton1="M1",MouseButton2="M2",MouseButton3="M3",Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",Nine="9",Backquote="`",Minus="-",Equals="=",LeftBracket="[",RightBracket="]",BackSlash="\\",Semicolon=";",Quote="'",Comma=",",Period=".",Slash="/",Up="UP",Down="DOWN",Left="LEFT",Right="RIGHT"};
local function XF(qF)if not(qF)then
    return nil;
end;
local UF=LF[qF];
if UF then
    return UF;
end;
UF=z(qF,"^Keypad(.+)$");
if UF then
    return"NUM"..(LF[UF]or X(UF));
end;
return X(qF);
end;
PF,rF=ZF,XF;
end;
local function X(LF)if LF.KeyCode~=SF then
    return LF.KeyCode.Name;
end;
local SF=LF.UserInputType;
if SF==mF then
    return SF.Name;
elseif  SF==DF then
    return SF.Name;
elseif  SF==jF then
    return SF.Name;
end;
return nil;
end;
local SF={};
SF.win=b(12,12,14);
SF.bg=b(7,7,9);
SF.pop=b(19,19,23);
SF.hud=b(12,12,15);
SF.txt=b(230,230,236);
SF.sub=b(170,170,178);
SF.dim=b(112,112,122);
SF.faint=b(68,68,76);
SF.knob=b(146,146,154);
SF.acc=b(200,148,232);
SF.ink=b(22,14,28);
SF.ok=b(128,214,156);
SF.bad=b(255,112,118);
SF.warn=b(255,198,96);
local LF,ZF,XF={card=0.958,edge=0.935,sep=0.955,hov=0.972,ctl=0.952,ctle=0.925,ctlh=0.932,trk=0.885,line=0.94,tab=0.925,sel=0.952,phov=0.962,psel=0.945,pfil=0.955};
do
    local qF=Enum.FontWeight;
    ZF={};
    ZF.r=Font.new("rbxasset://fonts/families/BuilderSans.json",qF.Regular);
    ZF.m=Font.new("rbxasset://fonts/families/BuilderSans.json",qF.Medium);
    ZF.s=Font.new("rbxasset://fonts/families/BuilderSans.json",qF.SemiBold);
    ZF.b=Font.new("rbxasset://fonts/families/BuilderSans.json",qF.Bold);
    ZF.h=Font.new("rbxasset://fonts/families/Montserrat.json",qF.Bold);
    local UF,zF={geist={"geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RnOM4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RruM4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RQuQ4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_Re-Q4nQ.ttf"},onest={"onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPh9R-Zsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhxx-Zsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhKxiZsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhEhiZsg.ttf"},inter={"inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuLyfMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuI6fMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuGKYMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuFuYMZg.ttf"}},{{400,"Regular"},{500,"Medium"},{600,"SemiBold"},{700,"Bold"}};
    local function JF(yF,fF)fF=UF[fF]and fF or"geist";
    local kF,gF=UF[fF],table.create(4);
    for UF=1,4,1 do
        local QF=zF[UF];
        local zF=RF(yF.."/"..fF.."-"..QF[1]..".ttf","https://fonts.gstatic.com/s/"..kF[UF],20000);
        if not(zF)then
            return false;
        end;
        gF[UF]={name=QF[2],weight=QF[1],style="normal",assetId=zF};
    end;
    local UF,zF=yF.."/"..fF..".json",aF({name=fF,faces=gF});
    if zF then
        if not(NF.write(UF,zF))then
            return false;
        end;
    else
        return false;
    end;
    gF=IF(UF);
    if not gF then
        return false;
    end;
    ZF.r,ZF.m,ZF.s,ZF.b=Font.new(gF,qF.Regular),Font.new(gF,qF.Medium),Font.new(gF,qF.SemiBold),Font.new(gF,qF.Bold);
    return true;
end;
XF=JF;
end;
local IF={logo=106124864132557,code=106124864132557,aim=80648116191645,crosshair=83752373575368,target=121091323240554,dot=122878673716704,trigger=81854854241463,zap=109718589733073,eye=127234874352422,view=127234874352422,players=119713822992150,users=85332511060401,user=114567720540659,chams=132705178126217,world=75025349205767,globe=125685532120024,move=80792036653047,misc=133109875194066,skins=127369887384101,spray=97652569554326,bug=75649814233484,map=131325044235094,configs=97828544806816,folder=77937190465422,settings=106205298246017,cog=123222732420633,sliders=125396339381135,gear=109485777305919,save=122894934359450,chevron=71457658246709,right=101007429951147,dots=95127553964880,check=86817768619372,x=116396312853810,keyboard=121978468376124,plus=101123124881873,pencil=113132794872298,trash=126010725826757,refresh=106497040962250,load=109698732019071,copy=116378866141355,import=87776530532335,clock=136533241128438,wifi=104941258142372,layers=114499998778667,grip=128492050787735,bomb=85112456002145,shield=106509993556171,sparkles=105634041692696,sun=139232691165198,bell=84691420588185,gamepad=99293705721130,flag=121835250831612,feather=103991922506350,ram=82464660673318,cpu=105237370909681,skull=101060850237115,camera=114084146151777,volume=129861259578431,message=86432989388834,power=89331085993646,tap=98931495397575,scale=101030566996452,round=99439828273252,text=70694319369829,toggle=129483325318573};
local function qF(UF)if UF==nil then
    return"";
end;
local zF=IF[UF];
if zF then
    return"rbxassetid://"..zF;
end;
if type(UF)=="number"then return"rbxassetid://"..UF;
end;
return tostring(UF);
end;
local UF;
do
    local zF={Frame={BorderSizePixel=0,BackgroundTransparency=1},CanvasGroup={BorderSizePixel=0,BackgroundTransparency=1}};
    zF.ScrollingFrame={BorderSizePixel=0,BackgroundTransparency=1,ScrollBarThickness=0,ScrollBarImageColor3=YF,ScrollBarImageTransparency=1,CanvasSize=p(0,0,0,0),AutomaticCanvasSize=u,ScrollingDirection=Enum.ScrollingDirection.Y,ElasticBehavior=Enum.ElasticBehavior.Never};
    zF.TextLabel={BorderSizePixel=0,BackgroundTransparency=1,TextXAlignment=F.Left,TextSize=14,Text="",AutoLocalize=false};
    zF.TextButton={BorderSizePixel=0,BackgroundTransparency=1,AutoButtonColor=false,Text="",TextSize=14,AutoLocalize=false};
    zF.TextBox={BorderSizePixel=0,BackgroundTransparency=1,ClearTextOnFocus=false,TextXAlignment=F.Left,TextSize=14,Text="",AutoLocalize=false};
    zF.ImageLabel={BorderSizePixel=0,BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit};
    zF.ImageButton={BorderSizePixel=0,BackgroundTransparency=1,AutoButtonColor=false,ScaleType=Enum.ScaleType.Fit};
    local JF={TextLabel=true,TextButton=true,TextBox=true};
    local function yF(fF,kF,gF)local QF,cF=Instance.new(fF),zF[fF];
    if cF then
        for zF,HF in next,cF,nil do
            QF[zF]=HF;
        end;
    end;
    if JF[fF]then
        QF.FontFace=ZF.s;
        QF.TextColor3=SF.txt;
    end;
    fF=nil;
    if kF then
        for zF,JF in next,kF,nil do
            if zF=="Parent"then fF=JF;
        else
            QF[zF]=JF;
        end;
    end;
else
end;
if gF then
    for zF,JF in next,gF,nil do
        QF[zF]=SF[JF];
        QF:SetAttribute("t_"..zF,JF);
    end;
end;
if fF then
    QF.Parent=fF;
end;
return QF;
end;
UF=yF;
end;
local function zF(JF,yF)return UF("UICorner",{CornerRadius=a(0,yF or 6),Parent=JF});
end;
local function JF(yF)return UF("UICorner",{CornerRadius=a(1,0),Parent=yF});
end;
local yF,fF;
do
    j[2]=setmetatable;
    j[1]={__mode="k"};
    local kF,gF=j[2]({},j[1]),1;
    local function QF(cF,HF,_F)local sF=UF("UIStroke",{Color=_F or YF,Transparency=HF or LF.edge,Thickness=gF,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Parent=cF});
    kF[sF]=true;
    return sF;
end;
local function cF(HF,_F)gF=HF<1 and 1/HF or 1;
for HF in next,kF,nil do
    if HF.Parent then
        HF.Thickness=_F and HF:IsDescendantOf(_F)and gF or 1;
    else
        kF[HF]=nil;
    end;
end;
end;
yF,fF=QF,cF;
end;
local function kF(gF,QF,cF,HF,_F)return UF("UIPadding",{PaddingLeft=a(0,QF or 0),PaddingRight=a(0,cF or 0),PaddingTop=a(0,HF or 0),PaddingBottom=a(0,_F or 0),Parent=gF});
end;
local function gF(QF,cF,HF)return UF("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=a(0,cF or 0),HorizontalAlignment=HF or l.Left,Parent=QF});
end;
local function QF(cF,HF,_F)return UF("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,Padding=a(0,HF or 0),HorizontalAlignment=_F or l.Left,VerticalAlignment=C.Center,Parent=cF});
end;
local C;
do
    local cF={};
    local function HF(_F,sF,FF,vF,uF)FF,vF,uF=FF or 0.16,vF or tF,uF or 0;
    local tF=vF.Name..FF..":"..uF;
    local VF=cF[tF];
    if VF then
    else
        VF=TweenInfo.new(FF,vF,Enum.EasingDirection.Out,0,false,uF);
        cF[tF]=VF;
    end;
    tF=G:Create(_F,VF,sF);
    tF:Play();
    return tF;
end;
C=HF;
end;
local function tF(cF,HF)local _F,sF=cF.AbsolutePosition,cF.AbsoluteSize;
return HF.X>=_F.X and HF.Y>=_F.Y and HF.X<=_F.X+sF.X and HF.Y<=_F.Y+sF.Y;
end;
local cF,HF={flags={},els={},fl={},profs={},dir="polar",thm=SF,fnt=ZF,ico=IF,ver="1.0.0"},{};
HF.md=AF.new();
HF.pops={};
HF.bmap={};
HF.drag={};
HF.open=false;
HF.dead=false;
HF.live=false;
HF.fn=0;
HF.unl={};
HF.bgt=0.08;
HF.blur=true;
j[2]=setmetatable;
j[1]={__mode="k"};
j[14]=(j[2]({},j[1]));
HF.hbg=j[14];
local function IF()local _F=HF.us;
return _F and _F.Scale or 1;
end;
local function _F()local sF=HF.tp;
if sF then
    return sF;
end;
local sF,FF=t:GetMouseLocation(),HF.probe;
if FF then
    return sF+FF.AbsolutePosition;
end;
return sF;
end;
local function sF(FF)local vF=FF.Position;
return B(vF.X,vF.Y);
end;
local function FF(vF)return vF==mF or vF==bF;
end;
local vF,uF,VF,eF,lF,CF,WF;
local function m7(D7,j7,h7,b7)local K7=HF.drag;
K7.mv=D7;
K7.up=j7;
K7.own=h7;
K7.ti=b7 and b7.UserInputType==bF and b7 or nil;
end;
local function D7(j7)local h7=HF.drag;
local b7=h7.up;
h7.mv=nil;
h7.up=nil;
h7.own=nil;
h7.ti=nil;
if b7 then
    b7(j7);
end;
end;
j[1]=setmetatable;
j[2]={__mode="k"};
local j7=j[1]({},j[2]);
local h7,b7;
do
    local function K7(S7,o7)local t7=HF.pops;
    local G7=S7 and y(t7,S7)or 0;
    for S7=#t7,G7+1,-1 do
        if tF(t7[S7].frame,o7)then
            return true;
        end;
    end;
    return false;
end;
local function S7(o7,t7)local G7,i7=o7.o,o7.p;
if G7.Parent==nil then
    o7.i=false;
    j7[o7]=nil;
end;
local Y7=o7.i and HF.open and(i7==nil or i7.isopen==true)and tF(G7,t7)and not K7(i7,t7);
if Y7~=o7.s then
    o7.s=Y7;
    if Y7 then
        o7.on();
    else
        o7.off();
    end;
end;
end;
local function K7()if next(j7)==nil then
    return;
end;
local o7=_F();
for t7 in next,j7,nil do
    S7(t7,o7);
end;
end;
local function o7(t7,G7,i7,Y7)local O7={o=t7,p=G7,on=i7,off=Y7,i=false,s=false};
MF(t7.MouseEnter,function()O7.i=true;
j7[O7]=true;
S7(O7,_F());
end);
MF(t7.MouseLeave,function()O7.i=false;
j7[O7]=nil;
S7(O7,_F());
end);
return O7;
end;
h7,b7=K7,o7;
end;
local function K7(S7,o7,t7,G7,i7,Y7)return b7(S7,o7,function()C(S7,{[t7]=i7},Y7 or 0.12);
end,function()C(S7,{[t7]=G7},Y7 or 0.12);
end);
end;
local function S7(o7,t7)local G7=0;
MF(o7.InputBegan,function(i7)local Y7=i7.UserInputType;
local O7=Y7==mF and HF.ph;
if Y7~=bF then
    if not O7 then
        return;
    end;
end;
G7+=1;
local Y7=G7;
local T7=O7 and _F()or sF(i7);
_(0.5,function()if Y7~=G7 then
    return;
elseif  HF.dead then
    return;
elseif  i7.UserInputState==KF then
    return;
end;
if O7 then
    if t:IsMouseButtonPressed(mF)then
        if(_F()-T7).Magnitude<10 then
            t7(i7);
        end;
    end;
elseif (sF(i7)-T7).Magnitude<10 then
    t7(i7);
end;
end);
end);
MF(o7.InputEnded,function(KF)if FF(KF.UserInputType)then
    G7+=1;
end;
end);
end;
local function KF(o7)return UF("TextButton",{Size=M(1,1),ZIndex=0,Parent=o7});
end;
local function o7(t7,G7,i7)if not(nF.shadow)then
    return nil;
end;
local Y7=(G7 or 12)/12;
G7=d(28*Y7+0.5);
return UF("ImageLabel",{Image=nF.shadow,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(40,40,56,56),SliceScale=Y7,ImageTransparency=i7 or 0,Position=A(-G7,-G7),Size=p(1,G7*2,1,G7*2),ZIndex=0,Parent=t7});
end;
local function t7()return HF.live==true and HF.open and HF.ft==nil and not HF.dead;
end;
j[2]=setmetatable;
j[1]={__mode="k"};
local G7=j[2]({},j[1]);
local i7;
do
    local Y7=Enum.EasingStyle.Cubic;
    local function O7(T7,x7,p7,A7,M7,a7)local B7,N7=G7[T7];
    if B7 then
        N7=B7;
    else
        if M7 and HF.live and not HF.dead or t7()then
            if not(T7.Parent)then
                T7.Visible=x7;
                if a7 then
                    a7();
                end;
                return;
            end;
        else
            T7.Visible=x7;
            if a7 then
                a7();
            end;
            return;
        end;
        if not x7 and not T7.Visible then
            if a7 then
                a7();
            end;
            return;
        end;
        local I7,R7=T7.AutomaticSize,T7.Size;
        local n7,E7,d7,w7=I7==v or I7==V,I7==u or I7==V,M7 and 20 or 0,T7.AnchorPoint;
        B7={};
        B7.p=T7.Parent;
        B7.pos=T7.Position;
        B7.ap=w7;
        B7.sz=R7;
        B7.n=0;
        B7.m=d7;
        B7.d=A(d7*(2*w7.X-1),d7*(2*w7.Y-1));
        B7.g=UF("CanvasGroup",{Position=B7.pos+B7.d,AnchorPoint=w7,Size=R7+A(d7*2,d7*2),AutomaticSize=I7,LayoutOrder=T7.LayoutOrder,ZIndex=T7.ZIndex,GroupTransparency=x7 and 1 or 0,Parent=B7.p});
        if d7>0 then
            kF(B7.g,d7,d7,d7,d7);
        end;
        G7[T7]=B7;
        T7.Parent=B7.g;
        T7.AnchorPoint=B(0,0);
        T7.Position=A(0,0);
        T7.Size=p(n7 and 0 or 1,n7 and R7.X.Offset or 0,E7 and 0 or 1,E7 and R7.Y.Offset or 0);
        N7=B7;
    end;
    N7.n=N7.n+1;
    local M7=N7.n;
    if x7 then
        T7.Visible=true;
    end;
    N7.g.Interactable=x7;
    local B7,I7,R7,n7,E7=N7.g,{GroupTransparency=x7 and 0 or 1},p7 or 0.2,x7 and GF or Y7,function(Y7)if Y7~=oF then
        return;
    elseif  N7.n~=M7 then
        return;
    elseif  G7[T7]~=N7 then
        return;
    end;
    G7[T7]=nil;
    if not(x7)then
        T7.Visible=false;
    end;
    pcall(function()T7.Parent=N7.p;
    T7.Position,T7.AnchorPoint,T7.Size=N7.pos,N7.ap,N7.sz;
end);
N7.g:Destroy();
if a7 then
    a7();
end;
end;
C(B7,I7,R7,n7,x7 and A7 or nil).Completed:Once(E7);
end;
i7=O7;
end;
local function Y7(O7)local T7=G7[O7];
if T7 then
    G7[O7]=nil;
    T7.g:Destroy();
end;
O7:Destroy();
end;
local function O7(T7)local x7=G7[T7];
return x7 and x7.pos or T7.Position;
end;
local function T7(x7,p7)local A7=G7[x7];
if A7 then
    A7.pos=p7;
    A7.g.Position=p7+A7.d;
else
    x7.Position=p7;
end;
end;
local function x7(p7,A7)local M7=G7[p7];
if M7 then
    M7.sz=A7;
    M7.g.Size=A7+A(M7.m*2,M7.m*2);
else
    p7.Size=A7;
end;
end;
j[1]=setmetatable;
j[2]={__mode="k"};
local p7=j[1]({},j[2]);
local function A7(M7,a7,B7)if p7[M7]==a7 then
    return;
end;
p7[M7]=a7;
i7(M7,a7,B7 or 0.2,nil,true);
end;
local M7,a7;
do
    local B7={};
    B7.__index=B7;
    local function N7(I7,R7,n7)local E7=HF.mt;
    if if E7 then
        not E7.Parent
    else
        not E7 then
            E7=UF("TextLabel",{Size=A(0,0),TextTransparency=1,Parent=HF.gui});
            HF.mt=E7;
        else
        end;
        E7.FontFace=R7 or ZF.s;
        E7.TextSize=n7 or 13;
        E7.Text=q(tostring(I7 or""));
        return E7.TextBounds.X;
    end;
    j[2]=setmetatable;
    j[1]={__mode="k"};
    local I7=j[2]({},j[1]);
    local function j(R7)MF(R7.DescendantAdded,function(R7)if I7[R7]then
        return;
    end;
    local n7=R7:IsA("TextBox")and"PlaceholderText"or(R7:IsA("TextLabel")or R7:IsA("TextButton"))and"Text";
    if not n7 then
        return;
    end;
    I7[R7]=true;
    local function I7()local E7=R7[n7];
    local d7=q(E7);
    if E7~=d7 then
        R7[n7]=d7;
    end;
end;
I7();
MF(R7:GetPropertyChangedSignal(n7),I7);
end);
end;
local function I7(R7)local n7=setmetatable({w=R7.w or 180,aw=R7.w==nil and not R7.raw,keep=R7.keep,par=R7.par,anchor=R7.anchor,md=AF.new(),isopen=false,px=0,py=0,an=0},B7);
n7.box=UF("Frame",{Size=A(n7.w,0),Visible=false,Parent=HF.pl});
local E7,d7=R7.rad or 10,UF("Frame",{Size=M(1,1),BackgroundTransparency=0,Parent=n7.box},{BackgroundColor3="pop"});
n7.frame=d7;
zF(d7,E7);
UF("UIGradient",{Rotation=90,Color=N(YF,S(0.84,0.84,0.86)),Parent=d7});
UF("UIGradient",{Rotation=90,Transparency=R(0.1,0.75),Parent=yF(d7,0.88)});
o7(d7,E7,0);
KF(d7);
local S=UF("Frame",{Size=p(1,0,0,46),BackgroundColor3=YF,BackgroundTransparency=0,ZIndex=1,Parent=d7});
zF(S,E7);
UF("UIGradient",{Rotation=90,Transparency=R({n(0,0.962),n(0.7,0.99),n(1,1)}),Parent=S});
S=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,ZIndex=2,Parent=d7});
n7.body=S;
MF(S:GetPropertyChangedSignal("AbsoluteSize"),function()n7:fit();
end);
if not(R7.raw)then
    kF(S,6,6,R7.title and 0 or 6,6);
    gF(S,6);
    if R7.title then
        n7:head(R7.title);
    end;
    n7.c=VF(S,R7.tab,n7);
    n7.c.tmp=R7.tmp;
end;
return n7;
end;
B7.head=function(S,R7)local n7=UF("Frame",{Size=p(1,0,0,38),LayoutOrder=-1,Parent=S.body});
S.ttl=q(tostring(R7 or""));
UF("TextLabel",{Position=A(12,1),Size=p(1,-48,1,0),Text=S.ttl,FontFace=ZF.h,TextSize=14,TextTruncate=W,Parent=n7},{TextColor3="txt"});
R7=UF("Frame",{AnchorPoint=B(1,0.5),Position=p(1,-2,0.5,1),Size=A(0,24),AutomaticSize=v,Parent=n7});
QF(R7,2,l.Right);
S.hd=n7;
S.hr=R7;
return n7;
end;
B7.fitw=function(S)local R7=IF();
local n7,E7=if S.ttl then
    w(172,12+N7(S.ttl,ZF.h,14)+16+S.hr.AbsoluteSize.X/R7+14)
else
    172,S.rws;
    if E7 then
        for d7=#E7,1,-1 do
            local w7=E7[d7];
            if w7.r.Parent then
                n7=if w7.r.Visible then
                    w(n7,w7.x+(w7.n and N7(q(w7.n))+8 or 0)+w7.af.AbsoluteSize.X/R7+26)
                else
                    n7;
                else
                    f(E7,d7);
                end;
            end;
        else
        end;
        S.w=d(P(n7,340)+0.5);
    end;
    B7.hbtn=function(S,N7,R7,n7)local E7=UF("ImageButton",{Size=A(24,24),BackgroundColor3=YF,BackgroundTransparency=1,Parent=S.hr});
    zF(E7,7);
    local d7=UF("ImageLabel",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(13,13),Image=qF(N7),Parent=E7},{ImageColor3="dim"});
    b7(E7,S,function()C(E7,{BackgroundTransparency=LF.pfil},0.12,GF);
    C(d7,{ImageColor3=SF[R7 or"txt"]},0.12,GF);
end,function()C(E7,{BackgroundTransparency=1},0.12,GF);
C(d7,{ImageColor3=SF.dim},0.12,GF);
end);
MF(E7.MouseButton1Click,n7);
return E7,d7;
end;
B7.fit=function(S)local N7=S.body.AbsoluteSize.Y/IF();
S.box.Size=A(S.w,d(N7+0.5));
end;
B7.clampit=function(S)local N7=S.box;
if N7.Parent then
    if not(HF.pl)then
        return;
    end;
else
    return;
end;
local R7,n7,E7,d7,w7=IF(),HF.pl.AbsolutePosition,HF.probe.AbsolutePosition,HF.gui.AbsoluteSize,S.frame.AbsoluteSize;
local P7,r7=E(n7.X+S.px*R7,E7.X+6,w(E7.X+6,E7.X+d7.X-w7.X-6)),E(n7.Y+S.py*R7,E7.Y+6,w(E7.Y+6,E7.Y+d7.Y-w7.Y-6));
N7.Position=A(d((P7-n7.X)/R7+0.5),d((r7-n7.Y)/R7+0.5));
end;
B7.place=function(S,N7,R7)local n7,E7=IF(),HF.pl.AbsolutePosition;
S.px,S.py=(N7-E7.X)/n7,(R7-E7.Y)/n7;
S.box.Position=A(S.px,S.py);
S:clampit();
E7,N7,R7=S.md,S.frame,function()S:clampit();
end;
E7:add(N7:GetPropertyChangedSignal("AbsoluteSize"):Connect(R7));
end;
local function S(N7)local R7=N7.cg;
if R7 then
    N7.cg=nil;
    if N7.frame.Parent==R7 then
        N7.frame.Parent=N7.box;
    end;
    R7:Destroy();
end;
end;
B7.settle=function(N7)N7.an=N7.an+1;
S(N7);
end;
B7.anim=function(N7,R7,n7)N7.an=N7.an+1;
local E7=N7.an;
local d7=N7.cg;
if d7 then
else
    d7=UF("CanvasGroup",{Position=A(-24,-24),Size=p(1,48,1,48),GroupTransparency=R7 and 1 or 0,Parent=N7.box});
    kF(d7,24,24,24,24);
    N7.cg=d7;
    N7.frame.Parent=d7;
end;
d7.Interactable=R7;
local w7,P7,r7={GroupTransparency=R7 and 0 or 1},R7 and 0.2 or 0.18,R7 and GF;
local R7,L7=C(d7,w7,P7,r7 or iF),function(iF)if iF~=oF then
    return;
elseif  N7.an~=E7 then
    return;
end;
S(N7);
if n7 then
    n7();
end;
end;
R7.Completed:Once(L7);
end;
B7.hide=function(S,iF)if not(S.isopen)then
    return;
end;
S.isopen=false;
S.md:clean();
if HF.drag.own==S then
    D7();
end;
local B7=HF.listen;
if B7 then
    if B7.c then
        if B7.c.pop==S then
            HF.listen=nil;
            B7.lst=false;
            B7:draw();
        end;
    end;
end;
B7=S.onclose;
if B7 then
    S.onclose=nil;
    B7();
end;
local B7,N7=S.box;
if S.keep then
    N7=function()B7.Visible=false;
end;
else
    S.dead=true;
    N7=function()B7:Destroy();
end;
end;
if iF or not t7()then
    S:settle();
    N7();
else
    S:anim(false,N7);
end;
end;
M7,a7=j,I7;
end;
local function j(S,iF)local B7=HF.pops;
local N7=#B7;
for I7=N7,w(S,1),-1 do
    local R7=B7[I7];
    B7[I7]=nil;
    R7:hide(iF);
end;
if N7>=w(S,1)then
    h7();
end;
end;
local function S(iF)j(1,iF);
end;
local function iF(B7)local N7=y(HF.pops,B7);
if N7 then
    j(N7);
end;
end;
local function B7(N7,I7,R7)local n7=HF.pops;
j((N7.par and y(n7,N7.par)or 0)+1);
n7[#n7+1]=N7;
N7.isopen=true;
N7.box.ZIndex=10+#n7;
N7.box.Visible=true;
if N7.aw then
    N7:fitw();
end;
N7:fit();
N7:place(I7,R7);
if t7()then
    N7:anim(true);
else
    N7:settle();
end;
h7();
end;
local function t7(N7)local I7=HF.pops;
for R7=#I7,1,-1 do
    local n7=I7[R7];
    if tF(n7.frame,N7)then
        j(R7+1);
        return;
    elseif  n7.anchor then
        if n7.anchor.Parent then
            if tF(n7.anchor,N7)then
                j(R7+1);
                return;
            end;
        end;
    end;
end;
S();
end;
local function N7(I7,R7)local n7=HF.bmap[R7];
if n7 then
else
    n7={};
    HF.bmap[R7]=n7;
end;
if not(y(n7,I7))then
    n7[#n7+1]=I7;
end;
end;
local function I7(R7,n7)local E7=HF.bmap[n7];
if not(E7)then
    return;
end;
local d7=y(E7,R7);
if d7 then
    f(E7,d7);
end;
if#E7==0 then
    HF.bmap[n7]=nil;
end;
end;
local R7={MouseButton1=true,MouseButton2=true,MouseButton3=true};
local function n7(E7)if E7 then
    if HF.open then
        if not(HF.root)then
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
if tF(HF.root,E7)then
    return true;
end;
local d7=HF.pops;
for w7=1,#d7,1 do
    if tF(d7[w7].frame,E7)then
        return true;
    end;
end;
return false;
end;
local function tF(E7)if HF.dead then
    return;
end;
local d7,w7=E7.UserInputType;
if d7==bF then
    w7=sF(E7);
    HF.tp=w7;
else
    if d7==mF or d7==DF or d7==jF then
        HF.tp=nil;
        w7=(_F());
    else
    end;
end;
local DF=HF.listen;
if DF then
    local P7=X(E7);
    if P7 then
        HF.listen=nil;
        DF.lst=false;
        if P7=="Escape"then DF:setkey(nil);
    elseif  P7=="Backspace"then DF:setkey(nil);
elseif  R7[P7]and DF.o.nomouse or P7=="MouseButton1"and n7(w7)then
    DF:draw();
else
    if R7[P7]then
        HF.eat=DF;
        _(0.35,function()if HF.eat==DF then
            HF.eat=nil;
        end;
    end);
end;
DF:setkey(P7);
end;
return;
end;
end;
if w7 then
    if d7~=jF then
        if#HF.pops>0 then
            t7(w7);
        end;
    end;
end;
if d7==bF then
    return;
end;
d7=X(E7);
if d7 then
    if t:GetFocusedTextBox()then
        return;
    elseif  n7(w7)then
        return;
    end;
else
    return;
end;
if d7=="Escape"then if HF.open then
    if#HF.pops>0 then
        iF(HF.pops[#HF.pops]);
        return;
    end;
end;
end;
E7=HF.bmap[d7];
if E7 then
    for DF=#E7,1,-1 do
        d7=E7[DF];
        if d7 then
            d7:bdown();
        end;
    end;
end;
end;
local function DF(jF)if HF.dead then
    return;
end;
local t7,n7,E7=jF.UserInputType,HF.drag,HF.tg;
if E7 and(t7==bF and E7.i==jF or t7==mF and E7.m)then
    HF.tg=nil;
    E7.tap(E7.m and _F()or sF(jF));
end;
if n7.mv then
    if t7==mF and not n7.ti then
        D7(true);
    elseif  t7==bF then
        if n7.ti==jF then
            D7(true);
        end;
    end;
end;
t7=X(jF);
if not t7 then
    return;
end;
E7=HF.bmap[t7];
if E7 then
    for X=#E7,1,-1 do
        n7=E7[X];
        if n7 then
            n7:bup();
        end;
    end;
end;
end;
local function X(jF,t7)local n7,E7=r(t7.X-jF.p0.X),r(t7.Y-jF.p0.Y);
if n7>6 then
    if n7>=E7 then
        HF.tg=nil;
        jF.drag(t7);
    elseif  E7>6 then
        HF.tg=nil;
    end;
elseif  E7>6 then
    HF.tg=nil;
end;
end;
local function jF(t7)if HF.dead then
    return;
end;
local n7,E7=t7.UserInputType,HF.drag;
if n7==hF then
    HF.tp=nil;
    local d7=HF.tg;
    if d7 then
        if d7.m then
            X(d7,_F());
        end;
    end;
    if E7.mv then
        if not(E7.ti)then
            E7.mv(_F());
        end;
    end;
    h7();
elseif  n7==bF then
    local n7=sF(t7);
    HF.tp=n7;
    local d7=HF.tg;
    if d7 then
        if d7.i==t7 then
            X(d7,n7);
        end;
    end;
    if E7.mv then
        if E7.ti==t7 then
            E7.mv(n7);
        end;
    end;
end;
end;
local function X()for t7,n7 in next,HF.bmap,nil do
    for E7=#n7,1,-1 do
        t7=n7[E7];
        if t7 then
            t7:bup();
        end;
    end;
end;
end;
local function t7(n7)local E7=n7 and y(HF.pops,n7);
j(E7 and E7+1 or 1);
end;
do
    local j={};
    j.__index=j;
    local n7,E7,d7=0,setmetatable,{__mode="k"};
    local w7=E7({},d7);
    local function E7(d7,P7,r7,L7)n7+=1;
    local Z7,X7=setmetatable,{id=n7,kind=L7,c=P7,o=r7,name=r7.name or r7.text or"",flag=r7.flag,cb=r7.cb or r7.callback,dis=false,an=0,tmp=r7.tmp or P7 and P7.tmp or false};
    return Z7(X7,d7);
end;
local function n7(d7)local P7=d7.h==true or(d7.o or 0)>0;
if d7.l==P7 then
    return;
end;
d7.l=P7;
local r7,L7,Z7=d7.hl,{},P7 and(d7.b.soft and LF.phov or LF.hov);
L7.BackgroundTransparency=Z7 or 1;
C(r7,L7,0.12,GF);
end;
local function d7(P7,r7)local L7=P7 and w7[P7];
if L7 then
    if not(L7.hl)then
        return;
    end;
else
    return;
end;
L7.o=w(0,(L7.o or 0)+(r7 and 1 or-1));
n7(L7);
end;
local P7={};
P7.__index=P7;
local function r7(L7,Z7,X7,q7)local U7=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,BackgroundColor3=YF,BackgroundTransparency=X7 and LF.card or 1,LayoutOrder=Z7,Parent=L7});
if X7 then
    zF(U7,7);
    yF(U7,LF.edge);
end;
gF(U7,0);
return setmetatable({f=U7,rows={},n=0,rad=X7 and 7 or 0,pop=q7,soft=not X7},P7);
end;
P7.fix=function(L7)local Z7,X7,q7=L7.rows;
for U7=1,#Z7,1 do
    local z7=Z7[U7];
    if z7.r.Visible then
        X7,q7=X7 or z7,z7;
    else
    end;
end;
local U7=L7.rad;
for z7=1,#Z7,1 do
    local J7=Z7[z7];
    if J7.sp then
        J7.sp.Visible=J7~=X7;
    end;
    z7=J7.hc and J7.hl;
    if z7 then
        local Z7,y7=U7>0 and J7==X7,U7>0 and J7==q7;
        J7.hc.CornerRadius=a(0,(Z7 or y7)and U7 or 0);
        if Z7 and not y7 then
            z7.Position,z7.Size=A(0,0),p(1,0,1,U7);
        elseif  y7 and not Z7 then
            z7.Position,z7.Size=A(0,-U7),p(1,0,1,U7);
        else
            z7.Position,z7.Size=A(0,0),M(1,1);
        end;
    end;
end;
L7.f.Visible=X7~=nil;
end;
P7.add=function(L7,Z7,X7)L7.n=L7.n+1;
local q7=UF("Frame",{Size=p(1,0,0,Z7),LayoutOrder=L7.n,Parent=L7.f});
local U7={r=q7,b=L7};
if not(L7.soft)then
    U7.sp=UF("Frame",{Size=p(1,0,0,1),BackgroundColor3=YF,BackgroundTransparency=LF.sep,ZIndex=3,Parent=q7});
end;
if if X7 then
    not X7
else
    L7.soft then
        U7.hl=UF("Frame",{Size=M(1,1),BackgroundColor3=YF,BackgroundTransparency=1,ZIndex=0,Parent=q7});
        zF(U7.hl,7);
        b7(q7,L7.pop,function()U7.h=true;
        n7(U7);
    end,function()U7.h=false;
    n7(U7);
end);
elseif  X7 then
else
    Z7=UF("Frame",{Size=M(1,1),ClipsDescendants=true,ZIndex=0,Parent=q7});
    U7.hl=UF("Frame",{Size=M(1,1),BackgroundColor3=YF,BackgroundTransparency=1,ZIndex=0,Parent=Z7});
    U7.hc=zF(U7.hl,0);
    b7(q7,L7.pop,function()U7.h=true;
    n7(U7);
end,function()U7.h=false;
n7(U7);
end);
end;
w7[q7]=U7;
X7=L7.rows;
X7[#X7+1]=U7;
L7:fix();
return q7,U7;
end;
P7.del=function(n7,L7)local Z7=w7[L7];
if not(Z7)then
    return;
end;
w7[L7]=nil;
local X7=n7.rows;
local q7=y(X7,Z7);
if q7 then
    f(X7,q7);
end;
L7:Destroy();
n7:fix();
end;
P7.clear=function(n7)local P7=n7.rows;
for L7=#P7,1,-1 do
    local Z7=P7[L7];
    w7[Z7.r]=nil;
    Z7.r:Destroy();
    P7[L7]=nil;
end;
n7.n=0;
n7:fix();
end;
j.get=function(n7)return n7.val;
end;
j.eff=function(n7)return n7.val;
end;
j.ser=function(n7)return n7.val;
end;
j.unser=function(n7,n7)return n7;
end;
j.load=function(n7)end;
j.draw=function(n7)end;
j.rw=function(n7)return n7.row or n7.host and n7.host.row;
end;
j.nexta=function(n7)n7.an=n7.an+1;
return n7.an*2;
end;
j.hostof=function(n7)if n7.accf then
    return n7;
end;
return n7.host;
end;
local function n7(P7,L7)local Z7=P7.accs;
if Z7 then
else
    Z7={};
    P7.accs=Z7;
end;
Z7[#Z7+1]=L7;
L7.host=P7;
if L7.name==""then L7.name=P7.name;
end;
end;
j.kbdraw=function(P7)local L7=P7.bnd;
if not(L7)then
    return;
end;
if P7.pv then
    CF(P7);
end;
local Z7,X7=L7.key,P7.kt;
if Z7 then
    if X7 then
    else
        local q7=P7:hostof();
        if not(q7)then
            return;
        end;
        local U7=UF("TextButton",{Size=A(0,18),AutomaticSize=v,TextSize=11,BackgroundColor3=YF,BackgroundTransparency=LF.ctl,LayoutOrder=(P7.lo or 1000000)-1,Parent=q7.accf},{TextColor3="dim"});
        zF(U7,4);
        yF(U7,LF.ctle);
        kF(U7,6,6,0,0);
        MF(U7.MouseButton1Click,function()uF(P7);
    end);
    P7.kt=U7;
    X7=U7;
end;
else
end;
if X7 then
    X7.Visible=Z7~=nil;
    if Z7 then
        X7.Text=rF(Z7);
        C(X7,{TextColor3=L7.act and SF.acc or SF.dim},0.12,GF);
    end;
end;
end;
j.bdown=function(P7)local L7=P7.bnd;
if L7 then
    if P7.dis then
        return;
    elseif  P7.dead then
        return;
    end;
else
    return;
end;
if L7.mode=="hold"then if not(L7.act)then
    L7.act=true;
    P7:draw();
    P7:fire();
end;
elseif  P7.kind=="tgl"then P7:set(not P7.val);
else
    L7.act=not L7.act;
    P7:draw();
    P7:fire();
end;
end;
j.bup=function(P7)local L7=P7.bnd;
if L7 then
    if L7.mode=="hold"then if L7.act then
        L7.act=false;
        P7:draw();
        P7:fire();
    end;
end;
end;
end;
j.onchange=function(P7,L7)local Z7=P7.ucb;
if Z7 then
else
    Z7={};
    P7.ucb=Z7;
end;
Z7[#Z7+1]=L7;
return P7;
end;
j.fire=function(P7,L7)local Z7=P7:eff();
if P7.flag then
    if not(P7.tmp)then
        cF.flags[P7.flag]=Z7;
        if P7.a~=nil then
            cF.flags[P7.flag.."_a"]=P7.a;
        end;
    end;
end;
local X7=P7.prof;
if X7 then
    if not(X7.ld)then
        X7.dirty=true;
        if tostring(X7.cur)==X7.g then
            X7:spread(P7);
        end;
    end;
end;
if not(L7)then
    if P7.cb then
        H(P7.cb,Z7,P7.a);
    end;
    X7=P7.ucb;
    if X7 then
        for L7=1,#X7,1 do
            H(X7[L7],Z7,P7.a);
        end;
    end;
end;
Z7=P7.dnt;
if Z7 then
    for L7=1,#Z7,1 do
        Z7[L7]:chkdep();
    end;
end;
if P7.ind then
    if not(P7.tmp)then
        vF();
    end;
end;
end;
j.dep=function(P7,L7,Z7)local X7=P7.deps;
if X7 then
else
    X7={};
    P7.deps=X7;
end;
X7[#X7+1]={src=L7,want=Z7};
Z7=L7.dnt;
if Z7 then
else
    Z7={};
    L7.dnt=Z7;
end;
if not(y(Z7,P7))then
    Z7[#Z7+1]=P7;
end;
P7:chkdep();
return P7;
end;
j.chkdep=function(P7)local L7,Z7=true,P7.deps;
if Z7 then
    for X7=1,#Z7,1 do
        local q7=Z7[X7];
        local Z7,U7=q7.src,q7.want;
        X7=Z7:eff();
        q7=if type(U7)=="function"then U7(X7)
    else
        if U7==nil then
            X7==true
        else
            if type(X7)=="table"then y(X7,U7)~=nil
        else
            X7==U7;
            if if q7 then
                Z7.dis
            else
                not q7 then
                    L7=false;
                    break;
                end;
            end;
        else
        end;
        P7:setdis(not L7);
    end;
    j.setdis=function(P7,L7)L7=L7==true;
    if P7.dis==L7 then
        return P7;
    end;
    P7.dis=L7;
    P7:draw();
    if P7.ind then
        if not(P7.tmp)then
            vF();
        end;
    end;
    local Z7=P7.accs;
    if Z7 then
        for X7=1,#Z7,1 do
            Z7[X7]:setdis(L7);
        end;
    end;
    Z7=P7.dnt;
    if Z7 then
        for L7=1,#Z7,1 do
            Z7[L7]:chkdep();
        end;
    end;
    return P7;
end;
j.vis=function(P7,L7)local Z7=P7.row;
if Z7 then
    Z7.Visible=L7~=false;
    local L7=w7[Z7];
    if L7 then
        L7.b:fix();
    end;
end;
return P7;
end;
j.setbind=function(P7,L7,Z7)local X7=P7.bnd;
if not(X7)then
    return P7;
end;
if X7.key then
    I7(P7,X7.key);
end;
X7.act=false;
X7.key=L7;
if Z7 then
    X7.mode=Z7;
end;
if L7 then
    N7(P7,L7);
end;
P7:kbdraw();
P7:draw();
P7:fire();
return P7;
end;
local function P7(L7)if L7 then
    iF(L7);
    L7.md:clean();
    L7.box:Destroy();
end;
end;
j.destroy=function(L7)if L7.dead then
    return;
end;
L7.dead=true;
local Z7=L7.bnd;
if Z7 then
    if Z7.key then
        I7(L7,Z7.key);
    end;
end;
if L7.kind=="kbd"then if L7.val then
    I7(L7,L7.val);
end;
end;
if HF.listen==L7 then
    HF.listen=nil;
end;
Z7=y(cF.els,L7);
if Z7 then
    f(cF.els,Z7);
end;
Z7=L7.prof;
if Z7 then
    local X7=y(Z7.els,L7);
    if X7 then
        f(Z7.els,X7);
    end;
end;
if L7.flag then
    if cF.fl[L7.flag]==L7 then
        cF.fl[L7.flag]=nil;
        cF.flags[L7.flag]=nil;
    end;
end;
Z7=L7.accs;
if Z7 then
    for X7=#Z7,1,-1 do
        Z7[X7]:destroy();
    end;
end;
Z7=L7.host;
if Z7 then
    if Z7.accs then
        local X7=y(Z7.accs,L7);
        if X7 then
            f(Z7.accs,X7);
        end;
    end;
end;
P7(L7.lp);
P7(L7.pp);
P7(L7.sp);
Z7=L7.row;
if Z7 then
    local P7=w7[Z7];
    if P7 then
        P7.b:del(Z7);
    elseif  Z7.Parent then
        Z7:Destroy();
    end;
elseif  L7.ctl then
    L7.ctl:Destroy();
end;
if L7.kt then
    L7.kt:Destroy();
end;
WF(L7);
vF();
end;
j.padset=function(w7,P7,L7)local Z7=w7.pd;
if not(Z7)then
    return w7;
end;
L7=if P7=="on"then L7==true
else
    if P7=="nm"then Z(tostring(L7 or""),1,24)
else
    if P7=="sz"then E(tonumber(L7)or 100,70,150)
else
    E(tonumber(L7)or 100,0,100);
    if Z7[P7]==L7 then
        return w7;
    end;
    Z7[P7]=L7;
    lF(w7);
    eF();
    return w7;
end;
local function w7(P7)if P7.tmp then
    return;
end;
local L7=cF.els;
L7[#L7+1]=P7;
L7=P7:ser();
P7.def=if type(L7)=="table"then c(L7)
else
    L7;
    if P7.flag then
        cF.fl[P7.flag]=P7;
        cF.flags[P7.flag]=P7:eff();
        if P7.a~=nil then
            cF.flags[P7.flag.."_a"]=P7.a;
        end;
        L7=P7.c and P7.c.tab;
        local Z7=L7 and L7.prof;
        if Z7 then
            if not(P7.o.noprof)then
                P7.prof=Z7;
                Z7.els[#Z7.els+1]=P7;
            end;
        end;
    end;
    if P7.ind then
        if P7.ind.on then
            vF();
        elseif  P7.bnd then
            if P7.bnd.key then
                vF();
            end;
        end;
    end;
    L7=P7.pd;
    if L7 then
        local Z7=P7.flag and HF.pads and HF.pads[P7.flag];
        if type(Z7)=="table"then L7.on=Z7.o==true;
        L7.sz=E(tonumber(Z7.s)or 100,70,150);
        L7.rd=E(tonumber(Z7.r)or 100,0,100);
        L7.nm=type(Z7.n)=="string"and Z(Z7.n,1,24)or"";
        local X7=Z7.p;
        L7.pos=type(X7)=="table"and#X7==4 and X7 or nil;
    end;
    lF(P7);
end;
end;
local P7={};
P7.__index=P7;
VF=function(L7,Z7,X7)return setmetatable({frame=L7,tab=Z7,pop=X7,n=0},P7);
end;
P7.blk=function(L7)local Z7=L7.cb;
if Z7 then
else
    L7.n=L7.n+1;
    Z7=r7(L7.frame,L7.n,true,L7.pop);
    L7.cb=Z7;
end;
return Z7;
end;
P7.brk=function(r7)r7.cb=nil;
end;
P7.row=function(r7,L7,Z7)return r7:blk():add(L7 or 30,Z7);
end;
P7.free=function(r7,L7)r7.cb=nil;
r7.n=r7.n+1;
return UF("Frame",{Size=p(1,0,0,L7 or 0),AutomaticSize=L7 and e or u,LayoutOrder=r7.n,Parent=r7.frame});
end;
P7.head=function(r7,L7)local Z7=r7:row(32,true);
UF("TextLabel",{Position=A(12,0),Size=p(1,-24,1,0),Text=tostring(L7 or""),FontFace=ZF.b,TextSize=13,TextTruncate=W,Parent=Z7});
return Z7;
end;
P7.space=function(r7,L7)return r7:free(L7 or 6);
end;
P7.div=function(r7)local L7=r7:free(1);
UF("Frame",{Position=A(6,0),Size=p(1,-12,0,1),BackgroundColor3=YF,BackgroundTransparency=0.955,Parent=L7});
return L7;
end;
local function r7(L7,Z7)local X7=Z7.pop;
local q7=Z7:row(X7 and 28 or 30);
local U7,z7=UF("TextButton",{Size=M(1,1),ZIndex=1,Parent=q7}),UF("Frame",{AnchorPoint=B(1,0.5),Position=p(1,-10,0.5,0),Size=A(0,22),AutomaticSize=v,ZIndex=2,Parent=q7});
QF(z7,8,l.Right);
local J7,y7,f7,k7=12;
if L7.o.icon then
    y7,J7=UF("ImageLabel",{AnchorPoint=B(0,0.5),Position=p(0,12,0.5,0),Size=A(13,13),Image=qF(L7.o.icon),ZIndex=2,Parent=q7},{ImageColor3="txt"}),32;
    f7,k7=J7,y7;
else
    f7,k7=J7,y7;
end;
local J7,y7;
if L7.name~=""then y7=UF("TextLabel",{Position=A(f7,0),Size=p(1,-(f7+12),1,0),Text=L7.name,TextSize=13,TextTruncate=W,ZIndex=2,Parent=q7},{TextColor3="txt"});
MF(z7:GetPropertyChangedSignal("AbsoluteSize"),function()y7.Size=p(1,-(f7+18+z7.AbsoluteSize.X/IF()),1,0);
end);
if k7 then
    MF(y7:GetPropertyChangedSignal("TextColor3"),function()k7.ImageColor3=y7.TextColor3;
end);
end;
else
    y7=J7;
end;
if X7 then
    Z7=X7.rws;
    if Z7 then
    else
        Z7={};
        X7.rws=Z7;
    end;
    local X7,J7=#Z7+1,{r=q7};
    J7.n,J7.af,J7.x,Z7[X7]=y7 and L7.name,z7,f7,J7;
end;
L7.row=q7;
L7.hit=U7;
L7.accf=z7;
L7.lbl=y7;
return q7,U7,z7;
end;
local L7=setmetatable({},j);
L7.__index=L7;
P7.toggle=function(Z7,X7)X7=X7 or{};
local q7=E7(L7,Z7,X7,"tgl");
q7.val=X7.default==true;
q7.lo=1000000;
local U7,U7,z7=r7(q7,Z7);
Z7=UF("Frame",{Size=A(26,14),BackgroundColor3=YF,BackgroundTransparency=LF.trk,LayoutOrder=q7.lo,Parent=z7});
JF(Z7);
z7=UF("Frame",{AnchorPoint=B(0,0.5),Position=p(0,2,0.5,0),Size=A(10,10),BackgroundTransparency=0,Parent=Z7},{BackgroundColor3="knob"});
JF(z7);
q7.trk=Z7;
q7.kn=z7;
q7.bnd={key=nil,mode=X7.mode or"toggle",act=false};
q7.ind={on=X7.ind~=nil and X7.ind~=false,name=type(X7.ind)=="string"and X7.ind or""};
q7.pd={on=false,sz=100,rd=100,nm=""};
MF(U7.InputBegan,function(Z7)if FF(Z7.UserInputType)then
    q7.lpd=false;
end;
end);
MF(U7.MouseButton1Click,function()if q7.lpd then
    q7.lpd=false;
    return;
end;
if not(q7.dis)then
    q7:set(not q7.val);
end;
end);
MF(U7.MouseButton2Click,function()uF(q7);
end);
S7(U7,function()q7.lpd=true;
uF(q7);
end);
if X7.bind then
    q7.bnd.key=X7.bind;
    N7(q7,X7.bind);
end;
q7:draw(true);
w7(q7);
return q7;
end;
L7.eff=function(Z7)local X7=Z7.bnd;
if X7.act then
    if X7.mode=="hold"then return not Z7.val;
end;
end;
return Z7.val;
end;
L7.set=function(Z7,X7,q7)X7=X7==true;
if Z7.val==X7 then
    return Z7;
end;
Z7.val=X7;
Z7:draw();
Z7:fire(q7);
return Z7;
end;
L7.load=function(Z7,X7)if type(X7)=="boolean"then Z7:set(X7);
end;
end;
L7.draw=function(L7,Z7)local X7,q7=L7:eff(),L7.dis;
local U7,z7,J7,y7,f7,k7,g7=q7 and SF.faint or(X7 and L7.o.risky and SF.bad or SF.txt),X7 and SF.acc or YF,X7 and(q7 and 0.6 or 0)or(q7 and 0.95 or LF.trk),X7 and YF or SF.knob,p(0,X7 and 14 or 2,0.5,0),q7 and 0.55 or 0,L7.lbl;
if Z7 then
    if g7 then
        g7.TextColor3=U7;
    end;
    L7.trk.BackgroundColor3,L7.trk.BackgroundTransparency=z7,J7;
    L7.kn.Position,L7.kn.BackgroundColor3,L7.kn.BackgroundTransparency=f7,y7,k7;
else
    if g7 then
        C(g7,{TextColor3=U7},0.14,GF);
    end;
    C(L7.trk,{BackgroundColor3=z7,BackgroundTransparency=J7},0.16,GF);
    C(L7.kn,{Position=f7,BackgroundColor3=y7,BackgroundTransparency=k7},0.2);
end;
L7:kbdraw();
end;
j.settings=function(L7,Z7)Z7=Z7 or{};
local X7=L7:hostof();
if not X7 then
    return nil;
end;
local q7,U7=L7.c,UF("ImageButton",{Size=A(14,14),Image=qF("dots"),LayoutOrder=-1,Parent=X7.accf},{ImageColor3="dim"});
K7(U7,q7.pop,"ImageColor3",SF.dim,SF.txt);
local z7=a7({w=Z7.w,keep=true,anchor=U7,par=q7.pop,tab=q7.tab,tmp=L7.tmp,title=Z7.title or L7.name});
z7.owner=L7;
z7.c.page,z7.c.sec=q7.page,q7.sec;
MF(U7.MouseButton1Click,function()if X7.dis then
    return;
end;
if z7.isopen then
    iF(z7);
    return;
end;
local Z7=X7.row;
d7(Z7,true);
function z7.onclose()d7(Z7,false);
end;
local Z7,X7=U7.AbsolutePosition,U7.AbsoluteSize;
B7(z7,Z7.X+X7.X+12,Z7.Y-8);
end);
L7.sp=z7;
return z7.c;
end;
j.color=function(L7,Z7)local X7=L7:hostof();
return X7 and L7.c:colorpicker(Z7 or{},X7);
end;
j.colorpicker=j.color;
j.dropdown=function(L7,Z7)local X7=L7:hostof();
return X7 and L7.c:dropdown(Z7 or{},X7);
end;
j.slider=function(L7,Z7)local X7=L7:hostof();
return X7 and L7.c:slider(Z7 or{},X7);
end;
local L7=setmetatable({},j);
L7.__index=L7;
local function Z7(X7,q7,U7)local z7=UF("Frame",{Size=A(0,22),AutomaticSize=v,LayoutOrder=X7.lo,Parent=q7});
QF(z7,8);
local J7=UF("TextBox",{Size=A(0,18),AutomaticSize=v,BackgroundColor3=YF,BackgroundTransparency=LF.ctl,TextSize=11,TextXAlignment=F.Center,LayoutOrder=1,Parent=z7});
zF(J7,4);
yF(J7,LF.ctle);
kF(J7,7,7,0,0);
UF("UISizeConstraint",{MinSize=B(40,18),Parent=J7});
q7=UF("TextButton",{Size=A(X7.o.sw or 72,18),LayoutOrder=2,Parent=z7});
local y7=UF("Frame",{AnchorPoint=B(0,0.5),Position=M(0,0.5),Size=p(1,0,0,4),BackgroundColor3=YF,BackgroundTransparency=LF.trk,Parent=q7});
JF(y7);
local f7=UF("Frame",{Size=M(0,1),BackgroundTransparency=0,Parent=y7},{BackgroundColor3="acc"});
JF(f7);
local k7=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0,0.5),Size=A(10,10),BackgroundColor3=YF,BackgroundTransparency=0,ZIndex=3,Parent=y7});
JF(k7);
X7.ctl=z7;
X7.vl=J7;
X7.trk=q7;
X7.bar=y7;
X7.fil=f7;
X7.kn=k7;
X7.mv=function(z7)local f7,g7=y7.AbsolutePosition.X,y7.AbsoluteSize.X;
if g7<=0 then
    return;
end;
local y7=X7.min+E((z7.X-f7)/g7,0,1)*(X7.max-X7.min);
if X7.bnd.act then
    X7:setbv(y7);
else
    X7:set(y7);
end;
end;
X7.mu=function()X7.drg=false;
local z7=X7.hov and 12 or 10;
C(k7,{Size=A(z7,z7)},0.14);
if X7.pend then
    X7.pend=false;
    X7:fire();
end;
end;
local function z7(y7)X7.drg=true;
C(k7,{Size=A(12,12)},0.14);
m7(X7.mv,X7.mu,U7,y7);
end;
MF(q7.InputBegan,function(y7)if X7.dis then
    return;
end;
local f7=y7.UserInputType;
local g7=f7==mF and HF.ph;
if f7==mF and not g7 then
    X7.mv(_F());
    z7(y7);
elseif  f7==bF or g7 then
    local f7={i=y7};
    f7.p0=g7 and _F()or sF(y7);
    f7.m=g7;
    f7.drag=function(g7)X7.mv(g7);
    z7(y7);
end;
f7.tap=function(z7)X7.mv(z7);
X7.mu();
end;
HF.tg=f7;
_(0.5,function()if HF.tg==f7 then
    HF.tg=nil;
    uF(X7);
end;
end);
end;
end);
MF(q7.MouseButton2Click,function()uF(X7);
end);
b7(q7,U7,function()X7.hov=true;
if not(X7.drg)then
    C(k7,{Size=A(12,12)},0.14);
end;
end,function()X7.hov=false;
if not(X7.drg)then
    C(k7,{Size=A(10,10)},0.14);
end;
end);
MF(J7.Focused,function()if X7.dis then
    J7:ReleaseFocus();
    return;
end;
X7.foc=true;
J7.Text=tostring(X7:eff());
J7.TextColor3=SF.acc;
d7(X7:rw(),true);
end);
MF(J7.FocusLost,function()if X7.foc then
    X7.foc=false;
    d7(X7:rw(),false);
end;
local q7=tonumber((U(J7.Text,"[^%d%.%-]","")));
if q7 then
    if X7.bnd.act then
        X7:setbv(q7);
    else
        X7:set(q7);
    end;
end;
X7:draw();
end);
end;
P7.slider=function(X7,q7,U7)q7=q7 or{};
local z7=E7(L7,X7,q7,"sld");
z7.min,z7.max=q7.min or 0,q7.max or 100;
z7.dec=q7.dec or q7.decimals or 0;
z7.step=q7.step or 10^(-z7.dec);
z7.pat="%."..z7.dec.."f";
z7.suf=q7.suffix or"";
z7.zero=q7.zero;
z7.val=z7:rnd(q7.default or z7.min);
z7.bnd={key=nil,mode=q7.mode or"hold",act=false,v=z7.val};
z7.ind={on=q7.ind~=nil and q7.ind~=false,name=type(q7.ind)=="string"and q7.ind or""};
z7.pd={on=false,sz=100,rd=100,nm=""};
if q7.bindvalue~=nil then
    z7.bnd.v=z7:rnd(q7.bindvalue);
end;
if U7 then
    n7(U7,z7);
    z7.lo=U7:nexta();
    Z7(z7,U7.accf,X7.pop);
else
    z7.lo=1000000;
    local U7,U7=r7(z7,X7);
    Z7(z7,z7.accf,X7.pop);
    MF(U7.MouseButton2Click,function()uF(z7);
end);
S7(U7,function()uF(z7);
end);
end;
if q7.bind then
    z7.bnd.key=q7.bind;
    N7(z7,q7.bind);
end;
z7:draw();
w7(z7);
return z7;
end;
L7.rnd=function(S7,Z7)local X7,q7=S7.min,S7.max;
Z7=E(tonumber(Z7)or X7,X7,q7);
local U7=S7.step;
Z7=if U7>0 then
    X7+d((Z7-X7)/U7+0.5)*U7
else
    Z7;
    return tonumber(L(S7.pat,E(Z7,X7,q7)));
end;
L7.eff=function(S7)local Z7=S7.bnd;
if Z7 then
    if Z7.act then
        return Z7.v;
    end;
end;
return S7.val;
end;
L7.set=function(S7,Z7,X7)Z7=S7:rnd(Z7);
if Z7==S7.val then
    return S7;
end;
S7.val=Z7;
S7:draw();
if S7.bnd.act then
    return S7;
end;
if S7.drg then
    if S7.o.release then
        S7.pend=true;
        return S7;
    end;
end;
S7:fire(X7);
return S7;
end;
L7.setbv=function(S7,Z7)Z7=S7:rnd(Z7);
local X7=S7.bnd;
if X7.v==Z7 then
    return S7;
end;
X7.v=Z7;
if X7.act then
    S7:draw();
    S7:fire();
end;
return S7;
end;
L7.load=function(S7,Z7)if type(Z7)=="number"then S7:set(Z7);
end;
end;
L7.fmtv=function(S7,Z7)local X7=S7.o.fmt;
if X7 then
    return X7(Z7);
end;
if S7.zero then
    if Z7<=S7.min then
        return S7.zero;
    end;
end;
return L(S7.pat,Z7)..S7.suf;
end;
L7.draw=function(L)local S7,L7,Z7,X7=L:eff(),L.dis,L.bnd,L.max-L.min;
local q7=X7>0 and(S7-L.min)/X7 or 0;
if L.drawn then
    C(L.fil,{Size=M(q7,1)},0.12);
    C(L.kn,{Position=M(q7,0.5)},0.12);
else
    L.drawn=true;
    L.fil.Size=M(q7,1);
    L.kn.Position=M(q7,0.5);
end;
L.fil.BackgroundTransparency=L7 and 0.6 or 0;
L.kn.BackgroundTransparency=L7 and 0.6 or 0;
if L.lbl then
    L.lbl.TextColor3=L7 and SF.faint or SF.txt;
end;
if not(L.vl:IsFocused())then
    L.vl.Text=L:fmtv(S7);
    q7,X7=L.vl,L7 and SF.faint or(Z7.act and SF.acc or SF.txt);
    q7.TextColor3=X7;
end;
L.vl.TextEditable=not L7;
L:kbdraw();
end;
local L=setmetatable({},j);
L.__index=L;
local function S7(L7,Z7,X7,q7)if X7 then
    for X7,U7 in next,Z7,nil do
        L7[X7]=U7;
    end;
else
    C(L7,Z7,q7 or 0.12,GF);
end;
end;
local function L7(Z7)local X7=UF("UIGradient",{Enabled=false,Parent=Z7});
local function q7()local U7=Z7.AbsoluteSize.X;
local z7=U7>1 and Z7.TextBounds.X>U7+1.5;
X7.Enabled=z7;
if z7 then
    local z7=E(1-18*IF()/U7,0.05,0.95);
    X7.Transparency=R({n(0,0),n(z7,0),n(1,1)});
end;
end;
MF(Z7:GetPropertyChangedSignal("TextBounds"),q7);
MF(Z7:GetPropertyChangedSignal("AbsoluteSize"),q7);
q7();
end;
local function n(Z7,X7,q7,U7,z7)z7=z7 or 22;
local J7=UF("TextButton",{Size=A(U7 and 0 or X7,z7),AutomaticSize=U7 and v or e,BackgroundColor3=YF,BackgroundTransparency=LF.ctl,LayoutOrder=q7 or 0,Parent=Z7});
zF(J7,6);
X7=yF(J7,LF.ctle);
kF(J7,9,8,0,0);
QF(J7,U7 and 2 or 6);
Z7=UF("TextLabel",{Size=U7 and A(0,z7)or p(1,-16,1,0),AutomaticSize=U7 and v or e,TextSize=12,ClipsDescendants=true,LayoutOrder=1,Parent=J7},{TextColor3="sub"});
if U7 then
    kF(Z7,0,4,0,0);
    UF("UISizeConstraint",{MaxSize=B(154,z7),Parent=Z7});
end;
L7(Z7);
return J7,Z7,UF("ImageLabel",{Size=A(10,10),Image=qF("chevron"),LayoutOrder=2,Parent=J7},{ImageColor3="dim"}),X7;
end;
local function Z7(X7,q7)local U7=UF("TextButton",{Size=A(0,22),AutomaticSize=v,LayoutOrder=q7 or 0,Parent=X7});
QF(U7,1);
X7=UF("TextLabel",{Size=A(0,22),AutomaticSize=v,TextSize=13,ClipsDescendants=true,LayoutOrder=1,Parent=U7},{TextColor3="sub"});
kF(X7,0,4,0,0);
UF("UISizeConstraint",{MaxSize=B(122,22),Parent=X7});
L7(X7);
return U7,X7,(UF("ImageLabel",{Size=A(12,12),Image=qF("right"),LayoutOrder=2,Parent=U7},{ImageColor3="dim"}));
end;
P7.dropdown=function(L7,X7,q7)X7=X7 or{};
local U7=E7(L,L7,X7,"drp");
U7.multi=X7.multi==true;
U7.values=X7.values or X7.options or{};
if U7.multi then
    U7.val={};
    local z7=X7.default;
    if type(z7)=="table"then for J7=1,#z7,1 do
        U7.val[J7]=z7[J7];
    end;
elseif  z7~=nil then
    U7.val[1]=z7;
end;
else
    U7.val=X7.default;
    if U7.val==nil then
        if not(X7.none)then
            U7.val=U7.values[1];
        end;
    end;
end;
U7.srt=function(z7,J7)return(y(U7.values,z7)or 0)<(y(U7.values,J7)or 0);
end;
U7.ind={on=X7.ind~=nil and X7.ind~=false,name=type(X7.ind)=="string"and X7.ind or""};
local z7=L7.pop;
U7.fly=z7~=nil and X7.par==nil and X7.box~=true;
local J7,y7,f7=X7.par,X7.w or 112,X7.lo;
if q7 then
    n7(q7,U7);
    U7.lo=q7:nexta();
    J7,y7,f7=q7.accf,X7.w or 96,U7.lo;
else
    if J7 then
    else
        U7.lo=1000000;
        local q7,k7=r7(U7,L7);
        J7,f7=U7.accf,U7.lo;
        MF(k7.MouseButton1Click,function()U7:flip();
    end);
    MF(k7.MouseButton2Click,function()uF(U7);
end);
if U7.fly then
    b7(q7,z7,function()U7.rh=true;
    U7:draw();
end,function()U7.rh=false;
U7:draw();
end);
end;
end;
end;
if U7.fly then
    U7.btn,U7.t,U7.ch=Z7(J7,f7);
else
    U7.btn,U7.t,U7.ch,U7.sk=n(J7,y7,f7,X7.auto,X7.h);
end;
U7.ctl=U7.btn;
b7(U7.btn,z7,function()U7.bh=true;
U7:draw();
end,function()U7.bh=false;
U7:draw();
end);
MF(U7.btn.MouseButton1Click,function()U7:flip();
end);
U7:draw(true);
w7(U7);
return U7;
end;
L.flip=function(n)if n.dis then
    return;
end;
if n.lp then
    if n.lp.isopen then
        iF(n.lp);
    else
        n:openlist();
    end;
else
    n:openlist();
end;
end;
L.has=function(n,L7)if n.multi then
    return y(n.val,L7)~=nil;
end;
return n.val==L7;
end;
L.none=function(n)if n.multi then
    return#n.val==0;
end;
return n.val==nil;
end;
L.text=function(n)if n:none()then
    return n.o.empty or(n.multi and not n.fly and"None"or"Select");
end;
if n.multi then
    local L7=#n.val;
    local Z7=table.create(L7);
    for X7=1,L7,1 do
        Z7[X7]=tostring(n.val[X7]);
    end;
    return g(Z7,", ");
end;
return tostring(n.val);
end;
L.draw=function(n,L7)local Z7=n.dis;
if Z7 then
    if n.lp then
        iF(n.lp);
        return;
    end;
end;
local X7,q7,U7=n.lp~=nil,if Z7 then
    not Z7
else
    n.bh or n.rh,n:none();
    n.t.Text=n:text();
    local z7,J7;
    if Z7 then
        z7,J7=SF.faint,SF.faint;
    else
        z7,J7=(X7 or q7)and SF.txt or(U7 and SF.dim or SF.sub),X7 and SF.txt or(q7 and SF.sub or SF.dim);
    end;
    S7(n.t,{TextColor3=z7},L7);
    U7=n.sk;
    if U7 then
        local z7,y7=n.btn,{};
        y7.BackgroundTransparency=(X7 or q7)and LF.ctlh or LF.ctl;
        S7(z7,y7,L7);
        S7(U7,{Transparency=X7 and 0.88 or LF.ctle},L7);
        y7,z7=n.ch,{ImageColor3=J7};
        z7.Rotation=X7 and 180 or 0;
        S7(y7,z7,L7,0.16);
    else
        S7(n.ch,{ImageColor3=J7},L7);
    end;
    if n.lbl then
        n.lbl.TextColor3=Z7 and SF.faint or SF.txt;
    end;
    q7=n.items;
    if q7 then
        Z7,X7,U7=n.hv,n.multi;
        for z7=1,#q7,1 do
            local J7=q7[z7];
            local q7,y7=n:has(J7.v),Z7==J7;
            U7=U7 or(q7 and not X7 and z7 or nil);
            local z7,f7=J7.t,{};
            f7.TextColor3=(q7 or y7)and SF.txt or SF.sub;
            S7(z7,f7,L7,0.1);
            if X7 then
                S7(J7.m,{BackgroundColor3=q7 and SF.acc or YF,BackgroundTransparency=q7 and 0 or LF.trk},L7,0.14);
                S7(J7.k,{Position=p(0,q7 and 12 or 2,0.5,0),BackgroundColor3=q7 and YF or SF.knob},L7,0.18);
            end;
        end;
        if n.cap then
            n.cap(Z7 and Z7.i,U7,L7);
        end;
    end;
end;
L.set=function(n,L7,Z7)if n.multi then
    local X7=n.val;
    L7=if L7==X7 then
        (c(L7))
    else
        L7;
        k(X7);
        if type(L7)=="table"then for q7=1,#L7,1 do
            local U7=L7[q7];
            if y(n.values,U7)then
                if not(y(X7,U7))then
                    X7[#X7+1]=U7;
                end;
            end;
        end;
    elseif  L7~=nil then
        if y(n.values,L7)then
            X7[1]=L7;
        end;
    end;
    Q(X7,n.srt);
else
    if L7~=nil then
        if not(y(n.values,L7))then
            return n;
        end;
    end;
    if n.val==L7 then
        return n;
    end;
    n.val=L7;
end;
n:draw();
n:fire(Z7);
return n;
end;
L.pick=function(n,L7)local Z7=n.val;
local X7=y(Z7,L7);
if X7 then
    if n.o.min1 then
        if#Z7==1 then
            return;
        end;
    end;
    f(Z7,X7);
else
    Z7[#Z7+1]=L7;
    Q(Z7,n.srt);
end;
n:draw();
n:fire();
end;
L.setvalues=function(n,L7)n.values=L7 or{};
if n.multi then
    L7=n.val;
    for Z7=#L7,1,-1 do
        if not(y(n.values,L7[Z7]))then
            f(L7,Z7);
        end;
    end;
elseif  n.val~=nil then
    if not(y(n.values,n.val))then
        n.val=n.values[1];
    end;
end;
if n.lp then
    if n.lp.isopen then
        iF(n.lp);
    end;
end;
n:draw();
n:fire();
return n;
end;
L.ser=function(n)if n.multi then
    return c(n.val);
end;
return n.val;
end;
L.load=function(n,c)if n.multi then
    if type(c)=="table"then n:set(c);
end;
elseif  c~=nil then
    n:set(c);
end;
end;
L.openlist=function(n)local L,c,L7,Z7=n.btn,n.fly,n.c and n.c.pop,n:rw();
local X7,q7=IF(),n.values;
local U7,z7,J7,y7,f7,k7=#q7,n.multi,28,2,8,5;
local g7=w(1,P(U7,f7));
local Q7,c7=g7*J7+(g7-1)*y7+10,a7({w=140,raw=true,rad=8,anchor=Z7 or L,par=L7});
local H7=w(U7,1)*J7+w(U7-1,0)*y7+10;
local _7=UF("ScrollingFrame",{Size=p(1,0,0,Q7),CanvasSize=p(0,0,0,H7),AutomaticCanvasSize=e,ZIndex=2,Parent=c7.body});
local s7=UF("Frame",{Position=A(k7,k7),Size=p(1,-10,0,J7),BackgroundColor3=YF,BackgroundTransparency=1,ZIndex=2,Parent=_7});
zF(s7,6);
local F7=yF(s7,1);
H7=UF("Frame",{Position=A(k7,k7),Size=p(1,-10,0,0),AutomaticSize=u,ZIndex=3,Parent=_7});
gF(H7,y7);
if U7==0 then
    UF("TextLabel",{Size=p(1,0,0,J7),Text="Nothing here",TextSize=13,TextXAlignment=F.Center,ZIndex=3,Parent=H7},{TextColor3="dim"});
end;
local v7;
local u7=0;
local function V7(e7,l7)local C7=e7~=nil;
if C7 then
    local W7=A(k7,k7+(e7-1)*(J7+y7));
    if l7 then
        s7.Position=W7;
    elseif  v7==nil then
        s7.Position=W7;
    elseif  v7~=e7 then
        C(s7,{Position=W7},0.22);
    end;
end;
v7=e7;
S7(s7,{BackgroundTransparency=C7 and 0.955 or 1},l7,0.14);
S7(F7,{Transparency=C7 and 0.93 or 1},l7,0.14);
end;
local function S7(y7,k7,s7)u7+=1;
if y7 then
    V7(y7 or k7,s7);
    return;
elseif  s7 then
    V7(y7 or k7,s7);
    return;
end;
local y7=u7;
_(0.08,function()if u7==y7 then
    if n.cap==S7 then
        V7(k7);
    end;
end;
end);
end;
n.cap=S7;
local y7,k7,s7=table.create(U7),z7 and 40 or 10;
local F7=0;
for v7=1,U7,1 do
    local u7=q7[v7];
    local V7=n:has(u7);
    s7=s7 or(V7 and v7 or nil);
    local e7=UF("TextButton",{Size=p(1,0,0,J7),LayoutOrder=v7,ZIndex=3,Parent=H7});
    local J7=UF("TextLabel",{Position=A(10,0),Size=p(1,-(10+k7),1,0),Text=tostring(u7),TextSize=13,TextColor3=V7 and SF.txt or SF.sub,TextTruncate=W,ZIndex=3,Parent=e7});
    local l7,C7;
    if z7 then
        l7=UF("Frame",{AnchorPoint=B(1,0.5),Position=p(1,-9,0.5,0),Size=A(22,12),BackgroundColor3=V7 and SF.acc or YF,BackgroundTransparency=V7 and 0 or LF.trk,ZIndex=3,Parent=e7});
        JF(l7);
        C7=UF("Frame",{AnchorPoint=B(0,0.5),Position=p(0,V7 and 12 or 2,0.5,0),Size=A(8,8),BackgroundColor3=V7 and YF or SF.knob,BackgroundTransparency=0,ZIndex=3,Parent=l7});
        JF(C7);
    else
    end;
    F7=w(F7,J7.TextBounds.X);
    local V7={b=e7,t=J7,m=l7,k=C7,v=u7,i=v7};
    b7(e7,c7,function()n.hv=V7;
    n:draw();
end,function()if n.hv==V7 then
    n.hv=nil;
    n:draw();
end;
end);
MF(e7.MouseButton1Click,function()if n.multi then
    n:pick(u7);
else
    iF(c7);
    n:set(u7);
end;
end);
y7[v7]=V7;
end;
H7=c and 0 or L.AbsoluteSize.X/X7;
c7.w=d(E(w(F7+10+k7+10+4,n.o.lw or 0,132),H7,w(H7,280))+0.5);
n.items=y7;
n.lp=c7;
d7(Z7,true);
c7.onclose=function()n.items=nil;
n.hv=nil;
n.lp=nil;
n.cap=nil;
d7(Z7,false);
n:draw();
end;
if s7 then
    if U7>f7 then
        _7.CanvasPosition=B(0,w(0,(s7-1)*30-d((g7-1)/2)*30));
    end;
end;
k7,f7,y7,q7,H7,U7=HF.probe.AbsolutePosition,HF.gui.AbsoluteSize,c7.w*X7,Q7*X7;
if c and L7 then
    _7,Q7,g7=L7.frame.AbsolutePosition,L7.frame.AbsoluteSize,Z7 or L;
    H7=_7.X+Q7.X+6*X7;
    H7,U7=if H7+y7>k7.X+f7.X-6 then
        _7.X-6*X7-y7
    else
        H7,g7.AbsolutePosition.Y+(g7.AbsoluteSize.Y-q7)/2;
    else
        local c,L7=L.AbsolutePosition,L.AbsoluteSize;
        H7,U7=n.o.par and c.X or c.X+L7.X-y7,c.Y+L7.Y+4*X7;
        U7=if U7+q7>k7.Y+f7.Y-6 then
            if c.Y-4*X7-q7>=k7.Y+6 then
                c.Y-4*X7-q7
            else
                U7
            else
                U7;
            end;
            S7(nil,(if z7 then
                not z7
            else
                s7)or nil,true);
                B7(c7,H7,U7);
                n:draw();
            end;
            local n=setmetatable({},j);
            n.__index=n;
            local function L(c,S7,L7)if not(nF.checker)then
                return nil;
            end;
            local Z7=UF("ImageLabel",{Size=M(1,1),Image=nF.checker,ScaleType=Enum.ScaleType.Tile,TileSize=A(S7 or 8,S7 or 8),ResampleMode=Enum.ResamplerMode.Pixelated,Parent=c});
            if L7==true then
                JF(Z7);
            elseif  L7 then
                zF(Z7,L7);
            end;
            return Z7;
        end;
        local function c(S7,L7,Z7,X7)local q7=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0,0.5),Size=A(L7,Z7),BackgroundTransparency=0,ZIndex=5,Parent=S7});
        zF(q7,X7);
        UF("UIStroke",{Color=YF,Thickness=2,Parent=q7});
        S7=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(L7+5,Z7+5),ZIndex=4,Parent=q7});
        zF(S7,X7+2);
        UF("UIStroke",{Color=OF,Transparency=0.72,Thickness=1,Parent=S7});
        return q7;
    end;
    local S7={"RGB","HEX","HSV"};
    P7.colorpicker=function(L7,Z7,X7)Z7=Z7 or{};
    local q7=E7(n,L7,Z7,"cpk");
    local U7=Z7.default or Z7.color or YF;
    q7.val=U7;
    q7.a=Z7.alpha or 1;
    q7.h,q7.s,q7.v=U7:ToHSV();
    U7=nil;
    if X7 then
        n7(X7,q7);
        q7.lo=X7:nexta();
        U7=X7.accf;
    else
        q7.lo=1000000;
        local n7,n7=r7(q7,L7);
        U7=q7.accf;
        MF(n7.MouseButton1Click,function()q7:flip();
    end);
end;
X7=UF("TextButton",{Size=A(16,16),LayoutOrder=q7.lo,Parent=U7});
zF(X7,5);
L(X7,4,5);
q7.swc=UF("Frame",{Size=M(1,1),BackgroundTransparency=0,ZIndex=2,Parent=X7});
zF(q7.swc,5);
yF(X7,0.86);
q7.sw=X7;
q7.ctl=X7;
MF(X7.MouseButton1Click,function()q7:flip();
end);
q7:draw();
w7(q7);
return q7;
end;
n.flip=function(n7)if n7.dis then
    return;
end;
if n7.pp then
    if n7.pp.isopen then
        iF(n7.pp);
    else
        n7:openpick();
    end;
else
    n7:openpick();
end;
end;
n.ser=function(n7)return dF(n7.val,n7.a);
end;
n.unser=function(n7,n7)return wF(n7)or n7;
end;
n.load=function(n7,L7)local Z7,X7=wF(L7);
if Z7 then
    n7:set(Z7,X7);
end;
end;
n.set=function(n7,L7,Z7,X7)if typeof(L7)~="Color3"then return n7;
end;
Z7=Z7 or n7.a;
if L7==n7.val then
    if Z7==n7.a then
        return n7;
    end;
end;
n7.val=L7;
n7.a=Z7;
local Z7,q7,U7=L7:ToHSV();
if q7>0 then
    if U7>0 then
        n7.h=Z7;
    end;
end;
n7.s=q7;
n7.v=U7;
n7:draw();
n7:fire(X7);
return n7;
end;
n.sethsv=function(n7,L7,Z7,X7,q7)n7.h=L7;
n7.s=Z7;
n7.v=X7;
if q7 then
    n7.a=q7;
end;
n7.val=K(L7,Z7,X7);
n7:draw();
n7:fire();
end;
n.draw=function(n7)n7.swc.BackgroundColor3=n7.val;
n7.swc.BackgroundTransparency=n7.dis and P(1,1.55-n7.a)or 1-n7.a;
if n7.lbl then
    n7.lbl.TextColor3=n7.dis and SF.faint or SF.txt;
end;
local L7=n7.pu;
if L7 then
    L7();
end;
end;
n.openpick=function(n)local n7,L7,Z7,X7=n,196,6,184;
local q7=a7({w=L7,raw=true,rad=8,anchor=n.row or n.sw,par=n.c and n.c.pop});
n7.pp=q7;
local U7=UF("Frame",{Size=A(L7,170),ZIndex=2,Parent=q7.body});
local z7=UF("TextButton",{Position=A(Z7,Z7),Size=A(X7,100),BackgroundTransparency=0,Parent=U7});
zF(z7,5);
L7=UF("Frame",{Size=M(1,1),BackgroundColor3=YF,BackgroundTransparency=0,Parent=z7});
zF(L7,5);
UF("UIGradient",{Transparency=R(0,1),Parent=L7});
L7=UF("Frame",{Size=M(1,1),BackgroundColor3=OF,BackgroundTransparency=0,Parent=z7});
zF(L7,5);
UF("UIGradient",{Rotation=90,Transparency=R(1,0),Parent=L7});
L7=UF("Frame",{Size=M(1,1),ZIndex=3,Parent=z7});
zF(L7,5);
yF(L7,0.92);
local J7=UF("Frame",{AnchorPoint=B(0.5,0.5),Size=A(9,9),ZIndex=5,Parent=z7});
JF(J7);
UF("UIStroke",{Color=YF,Thickness=2,Parent=J7});
L7=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(14,14),ZIndex=4,Parent=J7});
JF(L7);
UF("UIStroke",{Color=OF,Transparency=0.72,Thickness=1,Parent=L7});
local function y7(f7)local k7=UF("TextButton",{Position=A(Z7,f7-8),Size=A(X7,16),Parent=U7});
f7=UF("Frame",{AnchorPoint=B(0,0.5),Position=M(0,0.5),Size=p(1,0,0,8),BackgroundColor3=YF,BackgroundTransparency=1,Parent=k7});
zF(f7,3);
return k7,f7,c(f7,6,12,2);
end;
local c,f7,k7=y7(117);
f7.BackgroundTransparency=0;
L7=table.create(7);
for g7=0,6,1 do
    L7[g7+1]=I(g7/6,K(g7/6%1,1,1));
end;
UF("UIGradient",{Color=N(L7),Parent=f7});
local N,I,g7=y7(133);
L(I,4,3);
local L=UF("Frame",{Size=M(1,1),BackgroundTransparency=0,ZIndex=2,Parent=I});
zF(L,3);
UF("UIGradient",{Transparency=R(1,0),Parent=L});
local R=UF("Frame",{Position=A(Z7,144),Size=A(X7,20),Parent=U7});
QF(R,4);
y7=UF("TextButton",{Size=A(36,20),LayoutOrder=1,Parent=R});
local Z7=UF("ImageLabel",{AnchorPoint=B(0,0.5),Position=p(0,1,0.5,0),Size=A(9,9),Image=qF("chevron"),Parent=y7},{ImageColor3="dim"});
local X7=UF("TextLabel",{Position=A(13,0),Size=p(1,-13,1,0),TextSize=11,Parent=y7},{TextColor3="sub"});
b7(y7,q7,function()C(X7,{TextColor3=SF.txt},0.12,GF);
C(Z7,{ImageColor3=SF.sub},0.12,GF);
end,function()C(X7,{TextColor3=SF.sub},0.12,GF);
C(Z7,{ImageColor3=SF.dim},0.12,GF);
end);
local function Z7(U7,Q7)local c7=UF("TextBox",{Size=A(Q7 or 27,20),BackgroundColor3=YF,BackgroundTransparency=LF.ctl,TextSize=11,TextXAlignment=F.Center,ClipsDescendants=true,LayoutOrder=U7,Parent=R});
zF(c7,4);
local U7=yF(c7,LF.ctle);
MF(c7.Focused,function()C(U7,{Color=SF.acc,Transparency=0.5},0.14,GF);
end);
MF(c7.FocusLost,function()C(U7,{Color=YF,Transparency=LF.ctle},0.14,GF);
end);
return c7;
end;
local U7={};
m:rH(U7,0,Z7(2),Z7(3),(Z7(4)));
local Q7=Z7(5,89);
local c7=Z7(6);
local H7=UF("ImageButton",{Size=A(20,20),BackgroundColor3=YF,BackgroundTransparency=LF.ctl,LayoutOrder=7,Parent=R});
zF(H7,4);
yF(H7,LF.ctle);
local R=UF("ImageLabel",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(11,11),Image=qF("copy"),Parent=H7},{ImageColor3="dim"});
b7(H7,q7,function()C(H7,{BackgroundTransparency=LF.ctlh},0.12,GF);
C(R,{ImageColor3=SF.txt},0.12,GF);
end,function()C(H7,{BackgroundTransparency=LF.ctl},0.12,GF);
C(R,{ImageColor3=SF.dim},0.12,GF);
end);
local function R()local _7=n7.cm or"RGB";
X7.Text=_7;
local X7=_7=="HEX";
for s7=1,3,1 do
    U7[s7].Visible=not X7;
end;
Q7.Visible=X7;
return _7;
end;
n7.pu=function()local X7,_7=K(n7.h,1,1),n7.val;
z7.BackgroundColor3=X7;
J7.Position=M(n7.s,1-n7.v);
k7.Position=M(n7.h,0.5);
k7.BackgroundColor3=X7;
L.BackgroundColor3=_7;
g7.Position=M(n7.a,0.5);
g7.BackgroundColor3=_7;
X7=if(n7.cm or"RGB")=="HSV"then{d(n7.h*360+0.5),d(n7.s*100+0.5),d(n7.v*100+0.5)}
else
    {d(_7.R*255+0.5),d(_7.G*255+0.5),d(_7.B*255+0.5)};
    for K=1,3,1 do
        if not(U7[K]:IsFocused())then
            U7[K].Text=tostring(X7[K]);
        end;
    end;
    if not(Q7:IsFocused())then
        Q7.Text=dF(_7);
    end;
    if not(c7:IsFocused())then
        c7.Text=tostring(d(n7.a*255+0.5));
    end;
end;
R();
MF(y7.MouseButton1Click,function()n7.cm=S7[(y(S7,n7.cm or"RGB")or 0)%#S7+1];
R();
n7.pu();
end);
for K=1,3,1 do
    local R=U7[K];
    MF(R.FocusLost,function()local L=tonumber((U(R.Text,"[^%d%.]","")));
    if L then
        if(n7.cm or"RGB")=="HSV"then local R,S7,X7=n7.h,n7.s,n7.v;
        if K==1 then
            R=E(L,0,359.9)/360;
        else
            if K==2 then
                S7=E(L,0,100)/100;
            else
                X7=E(L,0,100)/100;
            end;
        end;
        n7:sethsv(R,S7,X7);
    else
        local R=n7.val;
        local S7={R.R*255,R.G*255,R.B*255,[K]=E(L,0,255)};
        n7:set(b(S7[1],S7[2],S7[3]));
    end;
end;
if n7.pu then
    n7.pu();
end;
end);
end;
MF(Q7.FocusLost,function()local K=Q7.Text;
local R,L=wF(K);
if R then
    n7:set(R,#U(K,"[^%x]","")==8 and L or n7.a);
end;
if n7.pu then
    n7.pu();
end;
end);
MF(c7.FocusLost,function()local K=tonumber((U(c7.Text,"[^%d%.]","")));
if K then
    n7:sethsv(n7.h,n7.s,n7.v,E(K,0,255)/255);
end;
if n7.pu then
    n7.pu();
end;
end);
MF(H7.MouseButton1Click,function()local K=dF(n7.val,n7.a);
if pcall(setclipboard,K)then
    cF:notify("Copied {"..K.."}");
end;
end);
local function K(R,L)MF(R.InputBegan,function(R)local S7=R.UserInputType;
if FF(S7)then
    L(S7==bF and sF(R)or _F());
    m7(L,nil,q7,R);
end;
end);
end;
K(z7,function(R)local L,S7=z7.AbsolutePosition,z7.AbsoluteSize;
n7:sethsv(n7.h,E((R.X-L.X)/S7.X,0,1),1-E((R.Y-L.Y)/S7.Y,0,1));
end);
K(c,function(R)local L,c=f7.AbsolutePosition,f7.AbsoluteSize;
n7:sethsv(E((R.X-L.X)/c.X,0,0.9999),n7.s,n7.v);
end);
K(N,function(K)local N,R=I.AbsolutePosition,I.AbsoluteSize;
n7:sethsv(n7.h,n7.s,n7.v,E((K.X-N.X)/R.X,0,1));
end);
local K=n7:rw();
d7(K,true);
q7.onclose=function()n7.pu=nil;
n7.pp=nil;
d7(K,false);
end;
n7.pu();
L7,Z7=n.sw.AbsolutePosition,n.sw.AbsoluteSize;
B7(q7,L7.X+Z7.X+10,L7.Y-8);
end;
local K=setmetatable({},j);
K.__index=K;
P7.keybind=function(N,I)local R=I or{};
local I=E7(K,N,R,"kbd");
local n=R.default;
n=if typeof(n)=="EnumItem"then n.Name
else
    n;
    n=if n=="None"then nil
else
    n;
    I.val=n;
    I.lo=1000000;
    local L,L,c=r7(I,N);
    local S7=UF("TextButton",{Size=A(0,20),AutomaticSize=v,TextSize=11,BackgroundColor3=YF,BackgroundTransparency=LF.ctl,LayoutOrder=I.lo,Parent=c});
    zF(S7,5);
    kF(S7,8,8,0,0);
    UF("UISizeConstraint",{MinSize=B(44,20),Parent=S7});
    I.ks=yF(S7,LF.ctle);
    I.b=S7;
    I.ctl=S7;
    K7(S7,N.pop,"BackgroundTransparency",LF.ctl,LF.ctlh);
    local function N()if HF.eat~=I then
        if not(I.dis)then
            I:listen();
        end;
    end;
end;
MF(S7.MouseButton1Click,N);
MF(L.MouseButton1Click,N);
MF(S7.MouseButton2Click,function()if HF.eat~=I then
    if not(I.dis)then
        if not(R.nonone)then
            I:setkey(nil);
        end;
    end;
end;
end);
if n then
    if not(I.tmp)then
        N7(I,n);
    end;
end;
I:draw();
w7(I);
return I;
end;
K.listen=function(N)local I=HF.listen;
if I then
    if I~=N then
        I.lst=false;
        I:draw();
    end;
end;
HF.listen=N;
N.lst=true;
N:draw();
end;
K.setkey=function(N,I,R)N.lst=false;
if HF.listen==N then
    HF.listen=nil;
end;
if I==nil then
    if N.o.nonone then
        N:draw();
        return N;
    end;
end;
if I==N.val then
    N:draw();
    return N;
end;
if N.val then
    if not(N.tmp)then
        I7(N,N.val);
    end;
end;
N.val=I;
if I then
    if not(N.tmp)then
        N7(N,I);
    end;
end;
N:draw();
N:fire(R);
return N;
end;
K.set=function(N,I)return N:setkey(I);
end;
K.ser=function(N)return N.val or"None";
end;
K.unser=function(N,N)if N=="None"then return nil;
end;
return N;
end;
K.load=function(N,I)if I==nil then
    N:setkey(nil);
elseif  I=="None"then N:setkey(nil);
elseif  type(I)=="string"then N:setkey(I);
end;
end;
K.bdown=function(N)local I=N.o.onpress;
if I then
    if not(N.dis)then
        H(I,N.val);
    end;
end;
end;
K.bup=function(N)local I=N.o.onrelease;
if I then
    if not(N.dis)then
        H(I,N.val);
    end;
end;
end;
K.down=function(N)local I=N.val;
if not I then
    return false;
end;
if R7[I]then
    N=Enum.UserInputType[I];
    return t:IsMouseButtonPressed(N);
end;
local N,R=pcall(function()return Enum.KeyCode[I];
end);
return N and t:IsKeyDown(R)or false;
end;
K.draw=function(K)local N,I=K.b,K.lst==true;
N.Text=I and"..."or(rF(K.val)or"none");
C(N,{TextColor3=K.dis and SF.faint or(I and SF.acc or(K.val and SF.txt or SF.dim))},0.12,GF);
C(K.ks,{Color=I and SF.acc or YF,Transparency=I and 0.5 or LF.ctle},0.14,GF);
if K.lbl then
    K.lbl.TextColor3=K.dis and SF.faint or SF.txt;
end;
if K.lsh~=I then
    K.lsh=I;
    d7(K.row,I);
end;
end;
local K=setmetatable({},j);
K.__index=K;
P7.input=function(N,I)local R=I or{};
local I=E7(K,N,R,"inp");
I.val=tostring(R.default or"");
local n;
if I.name~=""then I.lo=1000000;
local L,L,c=r7(I,N);
n=UF("TextBox",{Size=A(R.w or 140,22),BackgroundColor3=YF,BackgroundTransparency=LF.ctl,Text=I.val,TextSize=13,PlaceholderText=R.placeholder or"",TextTruncate=W,ClipsDescendants=true,LayoutOrder=I.lo,Parent=c},{PlaceholderColor3="dim"});
zF(n,5);
kF(n,8,8,0,0);
I.sk=yF(n,LF.ctle);
MF(L.MouseButton1Click,function()if not(I.dis)then
    n:CaptureFocus();
end;
end);
else
    local L=N:row(30);
    I.row=L;
    local N=UF("TextBox",{Position=A(12,0),Size=p(1,-24,1,0),Text=I.val,TextSize=13,PlaceholderText=R.placeholder or"",TextTruncate=W,ClipsDescendants=true,ZIndex=2,Parent=L},{PlaceholderColor3="dim"});
    n=N;
end;
I.b=n;
I.ctl=n;
MF(n.Focused,function()I.foc=true;
d7(I.row,true);
if I.sk then
    C(I.sk,{Color=SF.acc,Transparency=0.5},0.14,GF);
end;
end);
MF(n.FocusLost,function(N)if I.foc then
    I.foc=false;
    d7(I.row,false);
end;
if I.sk then
    C(I.sk,{Color=YF,Transparency=LF.ctle},0.14,GF);
end;
I:set(n.Text);
if N then
    if R.onenter then
        H(R.onenter,I.val);
    end;
end;
end);
if R.live then
    MF(n:GetPropertyChangedSignal("Text"),function()if n:IsFocused()then
        if n.Text~=I.val then
            I.val=n.Text;
            I:fire();
        end;
    end;
end);
end;
I:draw();
w7(I);
return I;
end;
K.set=function(N,I,R)I=tostring(I or"");
local n=N.o.max;
I=if n then
    (Z(I,1,n))
else
    I;
    if N.b.Text~=I then
        N.b.Text=I;
    end;
    if I==N.val then
        return N;
    end;
    N.val=I;
    N:fire(R);
    return N;
end;
K.load=function(N,I)if type(I)=="string"then N:set(I);
end;
end;
K.draw=function(N)N.b.TextColor3=N.dis and SF.faint or SF.txt;
N.b.TextEditable=not N.dis;
if N.lbl then
    N.lbl.TextColor3=N.dis and SF.faint or SF.txt;
end;
end;
K.focus=function(K)K.b:CaptureFocus();
return K;
end;
local K=setmetatable({},j);
K.__index=K;
local N={ghost={tc="txt",ic="sub"},primary={tc="acc",ic="acc"},danger={tc="bad",ic="bad"}};
P7.button=function(I,R)R=R or{};
local n=E7(K,I,R,"btn");
local L,c=N[R.style or"ghost"]or N.ghost,I:free();
n.row=c;
local N=LF.card;
local rF=UF("TextButton",{Size=p(1,0,0,R.h or(I.pop and 28 or 30)),BackgroundColor3=YF,BackgroundTransparency=N,Parent=c});
zF(rF,7);
yF(rF,LF.edge);
c=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(0,20),AutomaticSize=v,Parent=rF});
QF(c,7);
if R.icon then
    n.ic=UF("ImageLabel",{Size=A(12,12),Image=qF(R.icon),LayoutOrder=1,Parent=c},{ImageColor3=L.ic});
end;
n.t=UF("TextLabel",{Size=A(0,20),AutomaticSize=v,Text=n.name,TextSize=13,LayoutOrder=2,Parent=c},{TextColor3=L.tc});
n.b=rF;
n.vr=L;
K7(rF,I.pop,"BackgroundTransparency",N,0.94);
MF(rF.MouseButton1Click,function()if not(n.dis)then
    if n.cb then
        H(n.cb);
    end;
end;
end);
n:draw();
return n;
end;
K.draw=function(N)N.t.TextTransparency=N.dis and 0.55 or 0;
if N.ic then
    N.ic.ImageTransparency=N.dis and 0.55 or 0;
end;
end;
K.press=function(N)if N.cb then
    H(N.cb);
end;
end;
K.settext=function(K,N)K.name=tostring(N or"");
K.t.Text=K.name;
return K;
end;
local K=setmetatable({},j);
K.__index=K;
P7.label=function(N,I)I=(if type(I)=="string"then{text=I}
else
    I)or{};
    local R,n=E7(K,N,I,"lbl"),N:row(I.h or 30,true);
    n.AutomaticSize=u;
    R.row=n;
    N=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,Parent=n});
    kF(N,12,12,8,8);
    R.l=UF("TextLabel",{Size=p(1,0,0,14),AutomaticSize=u,TextWrapped=true,RichText=I.rich==true,TextSize=13,TextXAlignment=I.center and F.Center or F.Left,Text=R.name,Parent=N},{TextColor3=I.bright and"sub"or"dim"});
    return R;
end;
K.settext=function(K,N)K.name=tostring(N or"");
K.l.Text=K.name;
return K;
end;
local K=setmetatable({},j);
K.__index=K;
local function N(I)if type(I)=="table"then local R=I.value;
R=if R==nil then
    I.name
else
    R;
    return R,tostring(I.name or R),I.image,I.crop==true;
end;
return I,tostring(I),nil,false;
end;
local function I(R,n)local L=UF("TextButton",{Size=A(100,100),BackgroundColor3=YF,BackgroundTransparency=LF.card,LayoutOrder=n,Parent=R.gr});
zF(L,7);
local n={b=L,sk=yF(L,LF.edge),im=UF("ImageLabel",{AnchorPoint=B(0.5,0),Position=p(0.5,0,0,7),Size=p(1,-14,1,-34),Parent=L}),tl=UF("TextLabel",{AnchorPoint=B(0,1),Position=p(0,8,1,-7),Size=p(1,-16,0,16),FontFace=ZF.m,TextSize=12,TextXAlignment=F.Center,TextTruncate=W,TextColor3=SF.sub,Parent=L}),h=false};
b7(L,R.c.pop,function()n.h=true;
R:paint(n,true);
end,function()n.h=false;
R:paint(n,true);
end);
MF(L.MouseButton1Click,function()if not(R.dis)then
    if n.v~=nil then
        R:set(n.v);
    end;
end;
end);
return n;
end;
P7.cards=function(R,n)n=n or{};
local L=E7(K,R,n,"crd");
L.cols=E(d(tonumber(n.cols)or 3),1,6);
L.gap=6;
L.ratio=tonumber(n.ratio)or 0.75;
L.pool={};
L.items={};
L.idx={};
L.val=n.default;
local c=R:free();
L.row=c;
R=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,Parent=c});
L.gr=R;
L.grid=UF("UIGridLayout",{CellPadding=A(L.gap,L.gap),CellSize=A(100,100),FillDirectionMaxCells=L.cols,SortOrder=Enum.SortOrder.LayoutOrder,Parent=R});
MF(R:GetPropertyChangedSignal("AbsoluteSize"),function()L:fit();
end);
L:setvalues(n.values,true);
if L.val==nil then
    if L.items[1]then
        L.val=L.items[1].v;
    end;
end;
L:fit();
L:draw();
w7(L);
return L;
end;
K.fit=function(R)local n=R.gr.AbsoluteSize.X/IF();
if n<=0 then
    return;
end;
local L=R.cols;
local c=d((n-R.gap*(L-1))/L);
L=d((c-14)*R.ratio+34+0.5);
if R.cw~=c or R.ch~=L then
    R.cw=c;
    R.ch=L;
    R.grid.CellSize=A(c,L);
end;
end;
K.paint=function(R,n,L)local c,rF=n.v~=nil and n.v==R.val,R.dis;
local R,S7,R7,n7,w7,L7=c and SF.acc or YF,c and 0.9 or(n.h and not rF and LF.ctlh or LF.card),c and SF.acc or YF,c and 0.35 or LF.edge,rF and SF.faint or(c and SF.txt or(n.h and SF.txt or SF.sub)),rF and 0.55 or 0;
if L then
    C(n.b,{BackgroundColor3=R,BackgroundTransparency=S7},0.14,GF);
    C(n.sk,{Color=R7,Transparency=n7},0.14,GF);
    C(n.tl,{TextColor3=w7},0.14,GF);
    C(n.im,{ImageTransparency=L7},0.14,GF);
else
    n.b.BackgroundColor3,n.b.BackgroundTransparency=R,S7;
    n.sk.Color,n.sk.Transparency=R7,n7;
    n.tl.TextColor3=w7;
    n.im.ImageTransparency=L7;
end;
end;
K.draw=function(R)local n=R.pool;
for L=1,#n,1 do
    local c=n[L];
    if c.v~=nil then
        R:paint(c,true);
    end;
end;
end;
K.setvalues=function(R,n,L)local c,rF,S7={},{},R.pool;
if type(n)=="table"then for R7=1,#n,1 do
    local n7,w7,L7,Z7=N(n[R7]);
    if n7~=nil then
        if rF[n7]==nil then
            R7=#c+1;
            c[R7]={v=n7,t=w7,img=L7,crop=Z7};
            rF[n7]=R7;
        end;
    end;
end;
end;
R.items=c;
R.idx=rF;
for N=1,#c,1 do
    n=S7[N];
    if n then
    else
        n=I(R,N);
        S7[N]=n;
    end;
    local I=c[N];
    n.v=I.v;
    if n.t~=I.t then
        n.t=I.t;
        n.tl.Text=I.t;
    end;
    N=I.img or"";
    if n.img~=N then
        n.img=N;
        n.im.Image=N;
    end;
    N=I.crop and Enum.ScaleType.Crop or Enum.ScaleType.Fit;
    if n.im.ScaleType~=N then
        n.im.ScaleType=N;
    end;
    n.b.Visible=true;
    R:paint(n,false);
end;
for N=#c+1,#S7,1 do
    local I=S7[N];
    I.v=nil;
    I.h=false;
    I.b.Visible=false;
end;
if not(L)then
    if R.val~=nil then
        if rF[R.val]==nil then
            S7=c[1];
            R.val=S7 and S7.v or nil;
            R:draw();
            R:fire();
        end;
    end;
end;
return R;
end;
K.set=function(N,I,R)if I~=nil then
    if N.idx[I]==nil then
        return N;
    end;
end;
if N.val==I then
    return N;
end;
N.val=I;
N:draw();
N:fire(R);
return N;
end;
K.load=function(K,N)if N~=nil then
    K:set(N);
end;
end;
local K=setmetatable({},j);
K.__index=K;
P7.submenu=function(j,N)N=(if type(N)=="string"then{name=N}
else
    N)or{};
    local I=E7(K,j,N,"sub");
    I.lo=1000000;
    local R,n,L=r7(I,j);
    I.ch=UF("ImageLabel",{Size=A(12,12),Image=qF("right"),LayoutOrder=I.lo,Parent=L},{ImageColor3="dim"});
    local L=a7({w=N.w,keep=true,anchor=R,par=j.pop,tab=j.tab,tmp=j.tmp,title=N.title});
    L.owner=I;
    L.c.page,L.c.sec=j.page,j.sec;
    I.sp=L;
    MF(n.MouseButton1Click,function()if I.dis then
        return;
    end;
    if L.isopen then
        iF(L);
        return;
    end;
    d7(R,true);
    C(I.ch,{ImageColor3=SF.txt},0.12,GF);
    function L.onclose()d7(R,false);
    C(I.ch,{ImageColor3=SF.dim},0.12,GF);
end;
if L.aw then
    L:fitw();
end;
local N,n,c,iF,rF=IF(),R.AbsolutePosition,R.AbsoluteSize,HF.probe.AbsolutePosition,HF.gui.AbsoluteSize;
local R,S7,R7=L.w*N,n.X,n.X+c.X;
if j.pop then
    c=j.pop.frame;
    S7,R7=c.AbsolutePosition.X,c.AbsolutePosition.X+c.AbsoluteSize.X;
else
end;
c=R7+8*N;
B7(L,if c+R>iF.X+rF.X-6 then
    S7-8*N-R
else
    c,n.Y-6*N);
end);
I:draw();
return L.c,I;
end;
P7.menu=P7.submenu;
K.draw=function(j)if j.lbl then
    j.lbl.TextColor3=j.dis and SF.faint or SF.txt;
end;
end;
local j={};
j.__index=j;
local function K(N,I,R,n,L)local c=#I;
local iF=setmetatable({i=R or 1,b={},cb=n,n=c},j);
R=L~=nil;
n=UF("Frame",{Size=p(1,0,0,30),BackgroundColor3=YF,BackgroundTransparency=R and LF.pfil or LF.card,Parent=N});
zF(n,R and 8 or 7);
if not R then
    yF(n,LF.edge);
end;
kF(n,3,3,3,3);
iF.hl=UF("Frame",{Size=p(1/c,0,1,0),BackgroundColor3=YF,BackgroundTransparency=R and 0.935 or LF.tab,Parent=n});
zF(iF.hl,R and 6 or 5);
R=UF("Frame",{Size=M(1,1),ZIndex=2,Parent=n});
QF(R,0);
iF.f=n;
for N=1,c,1 do
    local n=UF("TextButton",{Size=p(1/c,0,1,0),Text=I[N],TextSize=13,LayoutOrder=N,ZIndex=2,Parent=R},{TextColor3="dim"});
    iF.b[N]=n;
    MF(n.MouseButton1Click,function()iF:set(N,true);
end);
b7(n,L,function()if iF.i~=N then
    C(n,{TextColor3=SF.sub},0.1,GF);
end;
end,function()if iF.i~=N then
    C(n,{TextColor3=SF.dim},0.1,GF);
end;
end);
end;
iF:paint(false);
iF:place(false);
return iF;
end;
j.place=function(N,I)local R=M((N.i-1)/N.n,0);
if I then
    C(N.hl,{Position=R},0.22);
else
    N.hl.Position=R;
end;
end;
j.paint=function(N,I)for R=1,#N.b,1 do
    local n,L=R==N.i,N.b[R];
    L.FontFace=n and ZF.b or ZF.s;
    R=n and SF.txt or SF.dim;
    if I then
        C(L,{TextColor3=R},0.14,GF);
    else
        L.TextColor3=R;
    end;
end;
end;
j.set=function(j,N,I)if N==j.i then
    return;
elseif  not(j.b[N])then
    return;
end;
j.i=N;
j:paint(true);
j:place(true);
if j.cb then
    j.cb(N,I);
end;
end;
P7.subtabs=function(j,N,I)local R=I or{};
local I,n=j:free(),table.create(#N);
local L=K(I,N,R.default or 1,function(K,c)t7(j.pop);
for iF=1,#n,1 do
    if iF~=K then
        n[iF].frame.Visible=false;
    end;
end;
i7(n[K].frame,true,0.2);
if c then
    if R.cb then
        H(R.cb,K,N[K]);
    end;
end;
end,j.pop);
for K=1,#N,1 do
    j.n=j.n+1;
    I=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,LayoutOrder=j.n,Visible=K==L.i,Parent=j.frame});
    gF(I,6);
    local N=VF(I,j.tab,j.pop);
    N.tmp,N.page,N.sec=j.tmp,j.page,j.sec;
    N.sub={s=L,i=K,up=j.sub};
    n[K]=N;
end;
j.cb=nil;
return n;
end;
uF=function(j)if j.tmp then
    return;
elseif  j.dead then
    return;
elseif  HF.dead then
    return;
elseif  HF.eat then
    return;
end;
local K=j.ind;
local N=j.bnd;
local I=j.pd;
if not K and not N then
    return;
end;
local R=a7({tmp=true,par=j.c and j.c.pop,title=j.name});
local n,L,c,iF,rF,uF,S7,t7,a7,R7,n7,E7,w7,P7=R.c,HF.ph and I~=nil;
if L then
    S7=n:toggle({name="Button",icon="tap",default=I.on,cb=function(r7)if r7 then
        if rF then
            if N.v==j.val then
                j:setbv(j.val>=j.max and j.min or j.max);
                rF:set(N.v,true);
            end;
        end;
    end;
    j:padset("on",r7);
end
});
t7=n:slider({name="Size",icon="scale",min=70,max=150,step=5,suffix="%",sw=56,default=I.sz,cb=function(r7)j:padset("sz",r7);
end
}):dep(S7);
a7=n:slider({name="Rounding",icon="round",min=0,max=100,step=5,suffix="%",sw=56,default=I.rd,cb=function(r7)j:padset("rd",r7);
end
}):dep(S7);
R7=n:input({name="Name",icon="text",placeholder=j.name,default=I.nm,max=24,live=true,w=104,cb=function(I)j:padset("nm",I);
end
}):dep(S7);
n:brk();
n7,E7,w7,P7=S7,t7,a7,R7;
else
    n7,E7,w7,P7=S7,t7,a7,R7;
end;
local I;
if N then
    if not L then
        uF=n:keybind({name="Key",icon="keyboard",default=N.key,cb=function(S7)if S7 then
            if not(N.key)then
                if rF then
                    if N.v==j.val then
                        j:setbv(j.val>=j.max and j.min or j.max);
                        rF:set(N.v,true);
                    end;
                end;
            end;
        end;
        if S7 then
            if not(N.key)then
                if K then
                    if not(K.on)then
                        K.on=true;
                        if c then
                            c:set(true,true);
                        end;
                    end;
                end;
            end;
        end;
        j:setbind(S7);
    end
});
else
end;
n:dropdown({name="Mode",icon="refresh",values={"Hold","Toggle"},default=N.mode=="hold"and"Hold"or"Toggle",w=96,cb=function(S7)j:setbind(N.key,S7=="Hold"and"hold"or"toggle");
end
});
if j.kind=="sld"then rF=n:slider({name="Value",icon="sliders",min=j.min,max=j.max,dec=j.dec,step=j.step,suffix=j.suf,zero=j.zero,fmt=j.o.fmt,sw=56,default=N.v,cb=function(rF)j:setbv(rF);
end
});
else
end;
I=uF;
else
    I=uF;
end;
local rF;
if K then
    n:brk();
    c=n:toggle({name="Show in list",icon="eye",default=K.on,cb=function(uF)K.on=uF;
    vF();
end
});
iF=n:input({name="List name",icon="pencil",placeholder=j.name,default=K.name,w=104,cb=function(uF)K.name=uF;
vF();
end
});
rF=iF;
else
    rF=iF;
end;
R:hbtn("trash","bad",function()if N then
    j:setbind(nil);
    if I then
        I:setkey(nil,true);
    end;
end;
if K then
    K.on=false;
    K.name="";
    if c then
        c:set(false,true);
    end;
    if rF then
        rF:set("",true);
    end;
end;
if L then
    j:padset("on",false):padset("sz",100):padset("rd",100):padset("nm","");
    n7:set(false,true);
    E7:set(100,true);
    w7:set(100,true);
    P7:set("",true);
end;
vF();
end);
local K=j:rw();
d7(K,true);
R.onclose=function()d7(K,false);
end;
n=_F();
B7(R,n.X+4,n.Y+4);
end;
end;
local j;
local K,N,I,R,n,L,c,iF,rF,uF,S7={"User","FPS","Ping","CPU","RAM","Time"};
do
    local t7=Font.new("rbxasset://fonts/families/SourceSansPro.json");
    local a7,B7=b(12,20,25),0.686274528503418;
    local R7=b(210,220,230);
    local n7=b(20,20,20);
    local function b(E7)return(U(U(U(U(E7,"<[^>]->",""),"&lt;","<"),"&gt;",">"),"&amp;","&"));
end;
local function E7(d7,w7)local P7=UF("TextLabel",{Position=A(1,1),Size=M(1,1),Text=d7.RichText and b(d7.Text)or d7.Text,FontFace=d7.FontFace,TextSize=d7.TextSize,TextXAlignment=d7.TextXAlignment,TextColor3=OF,TextTransparency=w7 or 0.2,ZIndex=d7.ZIndex,Parent=d7});
local w7=UF("TextLabel",{Size=M(1,1),Text=d7.Text,RichText=d7.RichText,FontFace=d7.FontFace,TextSize=d7.TextSize,TextXAlignment=d7.TextXAlignment,TextColor3=d7.TextColor3,ZIndex=d7.ZIndex+1,Parent=d7});
d7.TextTransparency=1;
MF(d7:GetPropertyChangedSignal("Text"),function()w7.Text=d7.Text;
P7.Text=d7.RichText and b(d7.Text)or d7.Text;
end);
MF(d7:GetPropertyChangedSignal("TextColor3"),function()w7.TextColor3=d7.TextColor3;
end);
return d7,w7,P7;
end;
local function b(d7,w7)d7.FontFace=t7;
d7.TextSize=16;
if d7.AutomaticSize==nil then
    d7.AutomaticSize=V;
end;
if d7.TextColor3==nil then
    if not(w7)then
        d7.TextColor3=YF;
    end;
end;
return E7(UF("TextLabel",d7,w7),0.15);
end;
local function t7(E7,d7)local w7=UF("Frame",{Size=A(25,14),LayoutOrder=d7,Parent=E7});
UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(1,14),BackgroundColor3=YF,BackgroundTransparency=0.392,Parent=w7});
return w7;
end;
local function E7(d7,w7,P7,r7,L7,Z7)return UF("ImageLabel",{Size=A(L7,L7),Image=qF(w7),ImageTransparency=Z7,LayoutOrder=P7,Parent=d7},r7 and{ImageColor3=r7}or nil);
end;
local function d7(w7,P7,r7)return UF("Frame",{Size=A(P7,1),LayoutOrder=r7,Parent=w7});
end;
local function w7(P7,r7,L7)local Z7=UF("ImageLabel",{Size=A(18,18),Image="rbxthumb://type=AvatarHeadShot&id="..r7.."&w=48&h=48",ScaleType=Enum.ScaleType.Crop,BackgroundColor3=n7,BackgroundTransparency=0,LayoutOrder=L7,Parent=P7});
JF(Z7);
return Z7;
end;
local function n7(P7,r7,L7)local Z7,X7=pcall(Instance.new,"UIShadow");
if Z7 then
    if X7 then
        X7.BlurRadius=a(0,8);
        X7.Spread=A(2,2);
        X7.Transparency=0.5;
        X7.Parent=r7;
        return;
    end;
end;
Z7=L7 and nF.pshadow or nF.bshadow;
if Z7 then
    UF("ImageLabel",{Image=Z7,ScaleType=Enum.ScaleType.Slice,SliceCenter=L7 and Rect.new(31,0,32,61)or Rect.new(24,24,28,28),Position=A(-14,-14),Size=L7 and p(1,28,0,62)or p(1,28,1,28),ZIndex=0,Parent=P7});
end;
end;
local function nF(P7,r7,L7,Z7)local X7=UF("Frame",{Size=A(0,34),LayoutOrder=L7 or 0,Parent=P7});
L7=UF("Frame",{Size=M(1,1),BackgroundColor3=a7,BackgroundTransparency=B7,ZIndex=1,Parent=X7});
if r7 then
    JF(L7);
else
    zF(L7,17);
end;
n7(X7,L7,r7);
local P7=UF("Frame",{AnchorPoint=B(0,r7 and 0.5 or 0),Position=M(0,r7 and 0.5 or 0),Size=Z7 and p(1,0,0,0)or A(0,0),AutomaticSize=Z7 and u or V,ZIndex=2,Parent=X7});
kF(P7,12,12,8,8);
local function L7()local q7=P7.AbsoluteSize;
x7(X7,Z7 and p(1,0,0,q7.Y)or A(q7.X,r7 and w(q7.Y,34)or q7.Y));
end;
MF(P7:GetPropertyChangedSignal("AbsoluteSize"),L7);
L7();
return X7,P7,L7;
end;
local function P7(r7,L7,Z7)local X7=UF("Frame",{Size=p(1,0,0,20),LayoutOrder=0,Parent=r7});
QF(X7,0);
E7(X7,L7,1,"acc",18,0.392);
d7(X7,8,2);
b({Text=Z7,LayoutOrder=3,Parent=X7});
X7=UF("Frame",{Size=p(1,0,0,10),LayoutOrder=1,Parent=r7});
UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=p(1,0,0,1),BackgroundColor3=YF,BackgroundTransparency=0.75,Parent=X7});
L7=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,LayoutOrder=2,Parent=r7});
gF(L7,4);
return L7;
end;
N={on=true,rows={},q=false};
local function r7(L7)local Z7=L7.kind;
if Z7=="tgl"then local X7=L7:eff();
return X7 and"ON"or"OFF",X7 and SF.acc or R7;
elseif  Z7=="sld"then return L7:fmtv(L7:eff()),L7.bnd.act and SF.acc or R7;
elseif  Z7=="drp"then return L7:text(),R7;
end;
return"",R7;
end;
local function L7()local Z7=N.f;
if Z7 then
    if HF.dead then
        return;
    end;
else
    return;
end;
local X7,q7,U7,z7,J7=N.rows,{},cF.els,0,0;
for y7=1,#U7,1 do
    local f7=U7[y7];
    y7=f7.ind;
    if y7 and not f7.dead and not f7.dis and(y7.on or f7.bnd and f7.bnd.key)then
        z7+=1;
        q7[f7]=true;
        local U7=X7[f7];
        if U7 then
        else
            local k7=UF("Frame",{Size=p(1,0,0,20),Parent=Z7});
            local Z7,g7,Q7=b({Size=A(0,20),AutomaticSize=v,TextColor3=R7,Parent=k7});
            local c7,H7,_7=b({AnchorPoint=B(1,0),Position=M(1,0),Size=A(0,20),AutomaticSize=v,TextXAlignment=F.Right,TextColor3=R7,Parent=k7});
            U7={f=k7,n=Z7,v=c7};
            X7[f7]=U7;
            g7.TextTransparency=1;
            Q7.TextTransparency=1;
            H7.TextTransparency=1;
            _7.TextTransparency=1;
            C(g7,{TextTransparency=0},0.22,GF);
            C(H7,{TextTransparency=0},0.22,GF);
            C(Q7,{TextTransparency=0.15},0.22,GF);
            C(_7,{TextTransparency=0.15},0.22,GF);
            MF(U7.n:GetPropertyChangedSignal("AbsoluteSize"),vF);
            MF(U7.v:GetPropertyChangedSignal("AbsoluteSize"),vF);
        end;
        U7.f.LayoutOrder=10+z7;
        U7.n.Text=y7.name~=""and y7.name or f7.name;
        local Z7,y7=r7(f7);
        U7.v.Text=Z7;
        C(U7.v,{TextColor3=y7},0.14,GF);
        J7=w(J7,U7.n.AbsoluteSize.X+w(U7.v.AbsoluteSize.X,26)+2);
    else
    end;
end;
for r7,Z7 in next,X7,nil do
    if not(q7[r7])then
        X7[r7]=nil;
        Z7.f:Destroy();
    end;
end;
X7=N.g;
x7(X7,A(24+w(132,d(J7+0.5)),0));
A7(X7,N.on and(HF.open or z7>0));
end;
vF=function()if N.q then
    return;
elseif  N.f then
    if HF.dead then
        return;
    end;
else
    return;
end;
N.q=true;
s(function()N.q=false;
L7();
end);
end;
local function r7(L7,Z7)local X7=UF("Frame",{Position=Z7,Size=A(156,0),AutomaticSize=u,Visible=false,Parent=L7});
Z7,L7=nF(X7,false,0,true);
gF(L7,0);
N.g,N.f=X7,P7(L7,"code","Keybinds");
N.hh=UF("TextButton",{Size=M(1,1),ZIndex=5,Visible=false,Parent=X7});
return X7;
end;
local function L7(Z7)local X7,q7=Z7.pv,Z7.pd;
X7.us.Scale=q7.sz/100;
X7.cr.CornerRadius=a(0,d(17*q7.rd/100+0.5));
X7.nl.Text=q7.nm~=""and q7.nm or Z7.name;
X7.fit();
end;
CF=function(a,Z7)local X7=a.pv;
if not(X7)then
    return;
end;
local q7=a.bnd;
local U7=if a.kind=="tgl"then a:eff()==true
else
    q7~=nil and q7.act==true;
    local q7,z7=a.dis and SF.faint or(U7 and SF.acc or YF),U7 and 0 or 0.392;
    if Z7 then
        X7.nl.TextColor3=q7;
        X7.ic.ImageColor3,X7.ic.ImageTransparency=q7,z7;
    else
        C(X7.nl,{TextColor3=q7},0.14,GF);
        C(X7.ic,{ImageColor3=q7,ImageTransparency=z7},0.14,GF);
    end;
end;
local function a(Z7)local X7=Z7.pd;
local q7=X7.pos;
if q7 then
else
    local U7,z7=cF.els,0.3;
    for J7=0,5,1 do
        z7=0.3+J7*0.07;
        J7=false;
        for y7=1,#U7,1 do
            local f7=U7[y7];
            y7=f7~=Z7 and f7.pv and f7.pd.pos;
            if y7 and r(y7[1]-0.82)<0.03 and r(y7[3]-z7)<0.035 then
                J7=true;
                break;
            end;
        end;
        if not J7 then
            break;
        end;
    end;
    q7={0.82,0,z7,0};
end;
local r=HF.gui.AbsoluteSize;
local U7,z7=(tonumber(q7[1])or 0.5)+(r.X>0 and(tonumber(q7[2])or 0)/r.X or 0),(tonumber(q7[3])or 0.5)+(r.Y>0 and(tonumber(q7[4])or 0)/r.Y or 0);
U7,z7=E(U7,0,1),E(z7,0,1);
X7.pos={U7,0,z7,0};
r=AF.new();
HF.md:add(r);
local AF=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(U7,z7),Size=A(0,34),Visible=false,ZIndex=25,Parent=HF.gui});
local q7=UF("Frame",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(0,34),ZIndex=1,Parent=AF});
local U7=UF("UIScale",{Parent=q7});
local z7=UF("Frame",{Size=M(1,1),BackgroundColor3=a7,BackgroundTransparency=B7,ZIndex=1,Parent=q7});
local a7=zF(z7,17);
n7(q7,z7,true);
local n7=UF("Frame",{Size=A(0,34),ZIndex=2,Parent=q7});
kF(n7,12,12,0,0);
QF(n7,0);
local J7=E7(n7,Z7.o.icon or(Z7.kind=="sld"and"sliders"or"toggle"),1,nil,18,0.392);
d7(n7,8,2);
local y7=b({AutomaticSize=e,Size=A(0,18),LayoutOrder=3,Parent=n7});
local e=UF("TextButton",{Size=M(1,1),ZIndex=5,Parent=AF});
local f7,k7,g7,Q7;
local c7=B(0,34);
local function H7()local _7=HF.gui.AbsoluteSize;
if f7 then
    return;
elseif  _7.X<=0 then
    return;
elseif  _7.Y<=0 then
    return;
end;
local s7,F7=X7.pos,c7*0.5;
local v7,u7=E(s7[1]*_7.X,F7.X,w(F7.X,_7.X-F7.X)),E(s7[3]*_7.Y,F7.Y,w(F7.Y,_7.Y-F7.Y));
T7(AF,M(v7/_7.X,u7/_7.Y));
end;
local function _7()local s7=U7.Scale;
if s7<=0 then
    return;
end;
local F7=y7.TextBounds;
local v7=d(F7.X/s7+0.5)+2;
y7.Size=A(v7,d(F7.Y/s7+0.5)+2);
F7=50+v7;
n7.Size=A(F7,34);
q7.Size=A(F7,34);
c7=B(d(F7*s7+0.5),d(34*s7+0.5));
x7(AF,A(c7.X,c7.Y));
H7();
end;
r:add(y7:GetPropertyChangedSignal("TextBounds"):Connect(_7));
r:add(HF.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(H7));
local n7={g=AF,us=U7,cr=a7,ic=J7,nl=y7,md=r,fit=_7};
Z7.pv=n7;
local function a7(q7)if q7.UserInputType==bF then
    return sF(q7);
end;
return _F();
end;
local function q7()return Z7.bnd and Z7.bnd.mode=="hold";
end;
local function U7(J7)f7=nil;
C(z7,{BackgroundTransparency=B7},0.14,GF);
if Q7 then
    local y7=O7(AF);
    X7.pos={y7.X.Scale,0,y7.Y.Scale,0};
    eF();
elseif  q7()then
    Z7:bup();
elseif  J7 then
    Z7:bdown();
end;
end;
r:add(e.InputBegan:Connect(function(e)if f7 then
    return;
elseif  HF.dead then
    return;
elseif  not(FF(e.UserInputType))then
    return;
end;
local X7,J7,y7,H7=O7(AF),HF.gui.AbsoluteSize;
y7,H7,f7=a7(e),B(X7.X.Scale*J7.X+X7.X.Offset,X7.Y.Scale*J7.Y+X7.Y.Offset),e;
k7,g7,Q7=y7,H7,false;
C(z7,{BackgroundTransparency=B7-0.2},0.08,GF);
if q7()then
    Z7:bdown();
end;
end));
r:add(t.InputChanged:Connect(function(e)if not(f7)then
    return;
end;
if f7.UserInputType==bF then
    if e~=f7 then
        return;
    end;
elseif  e.UserInputType~=hF then
    return;
end;
local hF=a7(e);
local a7,B7=hF.X-k7.X,hF.Y-k7.Y;
if not(Q7)then
    if a7*a7+B7*B7<64 then
        return;
    end;
    Q7=true;
    if q7()then
        Z7:bup();
    end;
end;
hF=HF.gui.AbsoluteSize;
if hF.X<=0 then
    return;
elseif  hF.Y<=0 then
    return;
end;
e=c7*0.5;
local Z7,X7=E(g7.X+a7,e.X,w(e.X,hF.X-e.X)),E(g7.Y+B7,e.Y,w(e.Y,hF.Y-e.Y));
T7(AF,M(Z7/hF.X,X7/hF.Y));
end));
r:add(t.InputEnded:Connect(function(e)if f7 then
    if e==f7 then
        U7(true);
    elseif  f7.UserInputType==mF then
        if e.UserInputType==mF then
            U7(true);
        end;
    end;
end;
end));
r:add(t.WindowFocusReleased:Connect(function()if f7 then
    U7(false);
end;
end));
return n7;
end;
lF=function(r)local e=r.pd;
if e then
    if r.tmp then
        return;
    elseif  HF.dead then
        return;
    elseif  not(HF.gui)then
        return;
    end;
else
    return;
end;
local mF,hF=HF.ph==true and e.on and not r.dead,r.pv;
if hF then
else
    if not(mF)then
        return;
    end;
    hF=(a(r));
end;
L7(r);
CF(r,true);
A7(hF.g,mF);
end;
local function a()local r=cF.els;
for e=1,#r,1 do
    lF(r[e]);
end;
end;
WF=function(r)local e=r.pv;
if e then
    r.pv=nil;
    e.md:clean();
    Y7(e.g);
end;
end;
I={on=true,use=false,rows={},list={},q=false};
local function r()local e=I.f;
if e then
    if HF.dead then
        return;
    end;
else
    return;
end;
local mF,hF,AF,lF,CF=I.rows,{},I.list,0,0;
for WF=1,#AF,1 do
    local a7=AF[WF];
    WF=a7.id;
    if hF[WF]then
    else
        lF+=1;
        hF[WF]=true;
        local B7=mF[WF];
        if B7 then
        else
            local n7=UF("Frame",{Size=p(1,0,0,20),Parent=e});
            QF(n7,0);
            local L7=w7(n7,WF,1);
            d7(n7,8,2);
            local Z7,X7,q7=b({Size=A(0,20),AutomaticSize=v,TextColor3=R7,LayoutOrder=3,Parent=n7});
            B7={f=n7,n=Z7};
            mF[WF]=B7;
            L7.ImageTransparency=1;
            L7.BackgroundTransparency=1;
            X7.TextTransparency=1;
            q7.TextTransparency=1;
            C(X7,{TextTransparency=0},0.22,GF);
            C(q7,{TextTransparency=0.15},0.22,GF);
            C(L7,{ImageTransparency=0,BackgroundTransparency=0},0.22,GF);
            MF(Z7:GetPropertyChangedSignal("AbsoluteSize"),j);
        end;
        B7.f.LayoutOrder=10+lF;
        B7.n.Text=a7.name;
        CF=w(CF,B7.n.AbsoluteSize.X+26);
    end;
end;
for WF,a7 in next,mF,nil do
    if not(hF[WF])then
        mF[WF]=nil;
        a7.f:Destroy();
    end;
end;
x7(I.g,A(24+w(132,d(CF+0.5)),0));
AF,e=I.g,I.use and I.on and(HF.open or lF>0);
A7(AF,e);
end;
j=function()if I.q then
    return;
elseif  I.f then
    if HF.dead then
        return;
    end;
else
    return;
end;
I.q=true;
s(function()I.q=false;
r();
end);
end;
local function r(e,mF)local hF=UF("Frame",{AnchorPoint=B(1,0),Position=mF,Size=A(156,0),AutomaticSize=u,Visible=false,Parent=e});
mF,e=nF(hF,false,0,true);
gF(e,0);
I.g,I.f=hF,P7(e,"eye","Spectators");
I.hh=UF("TextButton",{Size=M(1,1),ZIndex=5,Visible=false,Parent=hF});
return hF;
end;
cF.spectators=function(e,mF)e=I.list;
k(e);
if type(mF)=="table"then for hF=1,#mF,1 do
    local AF,lF,CF=mF[hF];
    if typeof(AF)=="Instance"and AF:IsA("Player")then
        lF,CF=AF.UserId,AF.DisplayName;
    else
        if type(AF)=="table"then lF,CF=(tonumber(AF.id)),AF.name;
    else
    end;
end;
if lF then
    if CF~=nil then
        hF,AF=#e+1,{id=lF};
        AF.name,e[hF]=tostring(CF),AF;
    end;
end;
end;
end;
j();
end;
R={on=true,show={"User","FPS","Ping","RAM","Time"},title="polar",v={},n=0};
local e={FPS="layers",Ping="wifi",CPU="cpu",RAM="ram",Time="clock"};
local function mF()local hF,AF=pcall(function()return x.PerformanceStats.CPU:GetValue();
end);
if(if hF then
    type(AF)~="number"else not hF)or AF<=0 then
        hF,AF=pcall(function()return x.RenderCPUFrameTime*1000;
    end);
else
end;
if hF then
    if type(AF)~="number"then return nil;
elseif  AF<=0 then
    return nil;
end;
else
    return nil;
end;
return E(d(AF*w(HF.fps or 60,1)/10+0.5),0,100);
end;
n=function()local hF=R.nl;
if not(hF)then
    return;
end;
hF.Text=R.title;
hF=R.v;
if hF.User then
    hF.User.Text=h.Name;
end;
if hF.FPS then
    hF.FPS.Text=tostring(HF.fps or 0);
end;
if hF.Ping then
    local AF,lF=pcall(h.GetNetworkPing,h);
    hF.Ping.Text=d((AF and lF or 0)*1000+0.5).."ms";
end;
if hF.CPU then
    local AF=mF();
    hF.CPU.Text=AF and AF.."%"or"-";
end;
if hF.RAM then
    local mF,AF=pcall(x.GetTotalMemoryUsageMb,x);
    hF.RAM.Text=(mF and d(AF+0.5)or 0).."mb";
end;
if hF.Time then
    hF.Time.Text=os.date("%H:%M");
end;
end;
L=function()local x=R.f;
if not(x)then
    return;
end;
local mF=x:GetChildren();
for hF=1,#mF,1 do
    if mF[hF]:IsA("GuiObject")then
        mF[hF]:Destroy();
    end;
end;
mF={};
R.v=mF;
local hF=0;
for AF=1,#K,1 do
    local lF=K[AF];
    if y(R.show,lF)then
        hF+=1;
        if hF>1 then
            t7(x,AF*2-1);
        end;
        local CF=UF("Frame",{Size=A(0,0),AutomaticSize=V,LayoutOrder=AF*2,Parent=x});
        QF(CF,0);
        if lF=="User"then w7(CF,h.UserId,1);
    else
        E7(CF,e[lF],1,nil,14,0.392);
    end;
    d7(CF,8,2);
    mF[lF]=b({LayoutOrder=3,Parent=CF});
else
end;
end;
R.n=hF;
R.p2.Visible=hF>0;
n();
end;
local function h(x,e)local mF=UF("Frame",{AnchorPoint=B(1,0),Position=e,Size=A(0,0),AutomaticSize=V,Visible=false,Parent=x});
e=UF("Frame",{Size=A(0,0),AutomaticSize=V,Parent=mF});
QF(e,10,l.Right);
local hF,hF=nF(e,true,1);
QF(hF,0);
E7(hF,"code",1,nil,18,0.392);
d7(hF,8,2);
R.nl=b({LayoutOrder=3,Parent=hF});
x,hF=nF(e,true,2);
QF(hF,0);
R.g,R.p2,R.f=mF,x,hF;
R.hh=UF("TextButton",{Size=M(1,1),ZIndex=10,Visible=false,Parent=mF});
L();
return mF;
end;
c={on=true,n=0,l={}};
local x={ok="ok",bad="bad",warn="warn"};
local function e(mF)local hF=y(c.l,mF);
if hF then
    f(c.l,hF);
end;
Y7(mF);
end;
cF.notify=function(f,mF,hF,AF)f=c.f;
if f then
    if HF.dead then
        return;
    elseif  not(c.on)then
        return;
    end;
else
    return;
end;
c.n=c.n+1;
local lF,CF=x[hF]or"acc",UF("Frame",{Size=A(0,34),LayoutOrder=c.n,Parent=f});
local x,f,hF=nF(CF,true);
x.Visible=false;
QF(f,0);
E7(f,"code",1,lF,18,0.15);
d7(f,8,2);
b({Text=HF.brand or"polar",LayoutOrder=3,Parent=f},{TextColor3=lF});
t7(f,4);
b({Text=PF(tostring(mF),SF.acc),RichText=true,LayoutOrder=5,Parent=f});
hF();
CF.Size=A(f.AbsoluteSize.X,34);
MF(x:GetPropertyChangedSignal("AbsoluteSize"),function()CF.Size=A(x.AbsoluteSize.X,34);
end);
f=c.l;
f[#f+1]=CF;
while#f>6 do
    e(f[1]);
end;
i7(x,true,0.24,nil,true);
_(AF or 4,function()if CF.Parent then
    if HF.dead then
        return;
    end;
else
    return;
end;
i7(x,false,0.3,nil,true,function()e(CF);
end);
end);
end;
cF.log=function(b,x,f,e)return b:notify(x,f,e);
end;
iF,rF,uF,S7=a,r7,h,r;
end;
local h={};
h.__index=h;
local function b(x,a,r,f)local e=UF("Frame",{Size=M(1,1),Visible=false,Parent=x.frame});
kF(e,10,10,0,0);
return setmetatable({tab=x,name=a,i=r,frame=e,sn=0,cols={},nc=E(d(tonumber(f and f.cols)or 2),1,4)},h);
end;
h.col=function(x,a)local r=x.cols;
a=E(d(tonumber(a)or 1),1,4);
if a>x.nc then
    x.nc=a;
end;
local f=x.nc;
if#r<f then
    for e=#r+1,f,1 do
        local mF=UF("ScrollingFrame",{ScrollBarThickness=0,Parent=x.frame});
        kF(mF,2,2,10,12);
        gF(mF,8);
        r[e]=mF;
    end;
    for x=1,f,1 do
        r[x].Position=p((x-1)/f,(x-1)*8/f,0,0);
        r[x].Size=p(1/f,-(f-1)*8/f,1,0);
    end;
end;
return r[a];
end;
h.section=function(x,a)a=(if type(a)=="string"then{name=a}
else
    a)or{};
    local r=a.side;
    local f=x:col(tonumber(if r=="left"then 1
else
    if r=="right"then x.nc>2 and x.nc or 2
else
    if r=="center"then 2
else
    if r=="middle"then 2
else
    r)or 1);
    x.sn=x.sn+1;
    local r=UF("Frame",{Size=p(1,0,0,0),AutomaticSize=u,LayoutOrder=x.sn,Parent=f});
    gF(r,6);
    f=VF(r,x.tab);
    f.page=x;
    f.sec={name=a.name or"",page=x,frame=r};
    if a.name then
        if a.name~=""then f.n=f.n+1;
        x=UF("Frame",{Size=p(1,0,0,14),LayoutOrder=f.n,Parent=r});
        UF("TextLabel",{Position=A(10,0),Size=p(1,-10,1,0),Text=a.name,FontFace=ZF.s,TextSize=12,TextTruncate=W,Parent=x},{TextColor3="dim"});
    end;
end;
return f;
end;
local x={};
x.__index=x;
x.pgdraw=function(a)local r=a.pages;
local f=#r>1;
for u=1,#r,1 do
    local e=r[u];
    local r,u=e==a.pg,e.btn;
    u.Visible=f;
    u.FontFace=r and ZF.b or ZF.s;
    C(u,{TextColor3=r and SF.txt or(e.hov and SF.sub or SF.dim)},0.14,GF);
end;
end;
x.page=function(a,r,f)if type(r)=="table"then r,f=r.name,r;
else
end;
local u=a.pages;
local e=b(a,r or"Main",#u+1,f);
u[#u+1]=e;
u=UF("TextButton",{Size=A(0,40),AutomaticSize=v,Text=e.name,TextSize=13,LayoutOrder=e.i,Parent=a.tr},{TextColor3="dim"});
e.btn=u;
b7(u,nil,function()e.hov=true;
a:pgdraw();
end,function()e.hov=false;
a:pgdraw();
end);
MF(u.MouseButton1Click,function()a:show(e.i);
end);
if not(a.pg)then
    a.pg=e;
    e.frame.Visible=true;
end;
a:pgdraw();
return e;
end;
x.show=function(b,a)local r=b.pages[a];
if r then
    if r==b.pg then
        return;
    end;
else
    return;
end;
S();
i7(b.pg.frame,false,0.12);
b.pg=r;
i7(r.frame,true,0.2,0.07);
b:pgdraw();
end;
x.section=function(b,a)return(b.pages[1]or b:page("Main")):section(a);
end;
x.navdraw=function(b)local a=b.win.cur==b;
local r=b.hov and not a;
b.nl.FontFace=a and ZF.b or ZF.s;
local f,u,e=b.ni,{},a and SF.acc or(r and SF.sub or SF.dim);
u.ImageColor3=e;
C(f,u,0.14,GF);
u,e,f=b.nl,{},a and SF.txt or(r and SF.sub or SF.dim);
e.TextColor3=f;
C(u,e,0.14,GF);
end;
x.hc=function(b)local a=b.hcc;
if a then
else
    a=VF(b.tl,b,nil);
    b.hcc=a;
end;
return a;
end;
x.tbdrop=function(b,a)a=a or{};
a.noprof=true;
b.tn=b.tn+1;
a.par=b.tl;
a.lo=b.tn;
a.auto=true;
a.h=a.h or 24;
return b:hc():dropdown(a);
end;
local b={};
b.__index=b;
x.profile=function(a,r)r=r or{};
local f=r.global or"Global";
local u,e={f},r.items or{};
for mF=1,#e,1 do
    if e[mF]~=f then
        u[#u+1]=e[mF];
    end;
end;
local e=setmetatable({tab=a,items=u,g=f,data={},els={},id=r.id or r.flag or a.name},b);
e.cur=y(u,r.default)and r.default or f;
a.prof=e;
e.idd=a:tbdrop({values=u,default=e.cur,cb=function(a)e:select(a);
end
});
cF.profs[#cF.profs+1]=e;
return e;
end;
b.store=function(a)local r=tostring(a.cur);
local f=a.data[r];
if f then
else
    if not(a.dirty)then
        if r~=a.g then
            return;
        end;
    end;
    f={};
    a.data[r]=f;
end;
r=a.els;
for u=1,#r,1 do
    a=r[u];
    f[a.flag]=a:ser();
end;
end;
b.apply=function(a)local r=tostring(a.cur);
local f=a.data[r];
f=if f==nil then
    if r~=a.g then
        a.data[a.g]
    else
        f
    else
        f;
        a.ld=true;
        r=a.els;
        for u=1,#r,1 do
            local e=r[u];
            u=f and f[e.flag];
            e:load(if u==nil then
                e.def
            else
                u);
            end;
            a.ld=false;
            a.dirty=false;
            if a.cb then
                H(a.cb,a.cur);
            end;
        end;
        b.select=function(a,r)if r==a.cur then
            return;
        elseif  not(y(a.items,r))then
            return;
        end;
        a:store();
        a.cur=r;
        if a.idd.val~=r then
            a.idd:set(r,true);
        end;
        a:apply();
    end;
    b.spread=function(a,r)local f=r.flag;
    for u,e in next,a.data,nil do
        if u~=a.g then
            e[f]=r:ser();
        end;
    end;
end;
b.get=function(a,r,f)local u=tostring(a.cur);
f=f~=nil and tostring(f)or u;
f=if u==a.g then
    a.g
else
    if y(a.items,f)then
        f
    else
        a.g;
        if f==u then
            return cF.flags[r];
        end;
        u=a.data[f];
        if u==nil then
            if f~=a.g then
                return a:get(r,a.g);
            end;
        end;
        local a,f=cF.fl[r],u and u[r];
        f=if f==nil then
            a and a.def
        else
            f;
            return if a then
                (a:unser(f))
            else
                f;
            end;
            b.ser=function(a)a:store();
            return{cur=a.cur,data=a.data};
        end;
        b.load=function(b,a)if type(a)~="table"then return;
    end;
    b.data=type(a.data)=="table"and a.data or{};
    if a.cur~=nil then
        if y(b.items,a.cur)then
            b.cur=a.cur;
            b.idd:set(a.cur,true);
        end;
    end;
    b:apply();
end;
local b={};
b.__index=b;
b.group=function(a)return a;
end;
b.barhl=function(a,r)local f=a.cur;
if not(f)then
    return;
end;
local u=f.nb;
if u.AbsoluteSize.X<=0 then
    return;
end;
f=IF();
local e,mF=(u.AbsolutePosition-a.bls.AbsolutePosition)/f,u.AbsoluteSize/f;
f,u=A(e.X,e.Y),A(mF.X,mF.Y);
if r then
    C(a.bhl,{Position=f,Size=u},0.24);
else
    a.bhl.Position,a.bhl.Size=f,u;
end;
end;
b.tab=function(a,r)r=(if type(r)=="string"then{name=r}
else
    r)or{};
    a.nn=a.nn+1;
    local f=setmetatable({win=a,o=r,name=r.name or"Tab",pages={},tn=0},x);
    local u=UF("TextButton",{Size=A(0,26),AutomaticSize=v,LayoutOrder=a.nn,ZIndex=4,Parent=a.bls});
    kF(u,10,12,0,0);
    QF(u,6);
    f.ni=UF("ImageLabel",{Size=A(13,13),Image=qF(r.icon or"misc"),LayoutOrder=1,ZIndex=4,Parent=u},{ImageColor3="dim"});
    f.nl=UF("TextLabel",{Size=A(0,26),AutomaticSize=v,Text=f.name,TextSize=13,LayoutOrder=2,ZIndex=4,Parent=u},{TextColor3="dim"});
    f.nb=u;
    f.frame=UF("Frame",{Size=M(1,1),Visible=false,Parent=a.body});
    f.tl=UF("Frame",{Size=A(0,40),AutomaticSize=v,Visible=false,LayoutOrder=10+a.nn,Parent=a.tl});
    QF(f.tl,8);
    f.tr=UF("Frame",{Size=A(0,40),AutomaticSize=v,Visible=false,Parent=a.tr});
    QF(f.tr,16,l.Right);
    b7(u,nil,function()f.hov=true;
    f:navdraw();
end,function()f.hov=false;
f:navdraw();
end);
MF(u.MouseButton1Click,function()a:select(f);
end);
MF(u:GetPropertyChangedSignal("AbsoluteSize"),function()if a.cur==f then
    a:barhl(true);
end;
end);
u=a.tabs;
u[#u+1]=f;
if a.cur then
    f:navdraw();
else
    a:select(f);
end;
return f;
end;
b.select=function(a,r)local f=a.cur;
if f==r then
    return;
end;
S();
a.cur=r;
if f then
    i7(f.frame,false,0.12);
    f.tl.Visible=false;
    f.tr.Visible=false;
    f:navdraw();
end;
i7(r.tl,true,0.2);
i7(r.tr,true,0.2);
i7(r.frame,true,0.2,f and 0.07 or nil);
r:navdraw();
a:barhl(f~=nil);
s(function()if a.cur==r then
    a:barhl(f~=nil);
end;
end);
end;
b.toggle=function(a,r)cF:toggle(r);
return a;
end;
local function a()end;
local r,f;
do
    r=function()return cF.dir.."/configs";
end;
local function u(e)return r().."/"..e..".json";
end;
local function e(mF)return Z(z(U(tostring(mF or""),"[\\/:%*%?\"<>|]",""),"^%s*(.-)%s*$")or"",1,40);
end;
local function Z()return os.date("%Y-%m-%d %H:%M");
end;
local function U(mF)if not(mF)then
    return nil;
end;
local hF=O7(mF);
return{hF.X.Scale,hF.X.Offset,hF.Y.Scale,hF.Y.Offset};
end;
local function mF(hF)if type(hF)=="table"then if#hF==4 then
    return p(tonumber(hF[1])or 0,tonumber(hF[2])or 0,tonumber(hF[3])or 0,tonumber(hF[4])or 0);
end;
end;
return nil;
end;
local function hF()local AF=HF.hold;
return{kbp=N and U(N.g),wmp=R and U(R.g),spp=I and U(I.g),mob=U(HF.mob),size=AF and{AF.Size.X.Offset,AF.Size.Y.Offset}or nil};
end;
local function U(AF)if type(AF)~="table"then return;
end;
local nF=mF(AF.kbp);
if nF then
    if N then
        if N.g then
            T7(N.g,nF);
        end;
    end;
end;
nF=mF(AF.wmp);
if nF then
    if R then
        if R.g then
            T7(R.g,nF);
        end;
    end;
end;
nF=mF(AF.spp);
if nF then
    if I then
        if I.g then
            T7(I.g,nF);
        end;
    end;
end;
nF=mF(AF.mob);
if nF then
    if HF.mob then
        T7(HF.mob,nF);
    end;
end;
local mF,nF=AF.size,HF.hold;
if nF then
    if type(mF)=="table"then if tonumber(mF[1])then
        if tonumber(mF[2])then
            nF.Size=A(w(680,d(tonumber(mF[1]))),w(400,d(tonumber(mF[2]))));
        end;
    end;
end;
end;
eF();
end;
local function mF()local AF,nF={flags={},binds={},inds={},profs={},ui=hF()},cF.profs;
for hF=1,#nF,1 do
    local PF=nF[hF];
    AF.profs[PF.id]=PF:ser();
end;
nF=cF.els;
for hF=1,#nF,1 do
    local PF=nF[hF];
    hF=PF.flag;
    if hF and PF.o.nocfg then
        AF.flags[hF]=PF:ser();
    elseif  hF then
        if not(PF.prof)then
            AF.flags[hF]=PF:ser();
        end;
        local nF=PF.bnd;
        if nF and(nF.key or PF.kind=="sld"and nF.v~=PF.val)then
            AF.binds[hF]={k=nF.key,m=nF.mode,v=nF.v};
        end;
        nF=PF.ind;
        if nF and(nF.on or nF.name~="")then
            AF.inds[hF]={on=nF.on,n=nF.name};
        end;
    end;
end;
return AF;
end;
local function hF(AF)if type(AF)~="table"then return false;
end;
local nF,PF,lF,CF,WF=type(AF.flags)=="table"and AF.flags or{},type(AF.binds)=="table"and AF.binds or{},type(AF.inds)=="table"and AF.inds or{},type(AF.profs)=="table"and AF.profs or{},cF.els;
for t7=1,#WF,1 do
    local i7=WF[t7];
    t7=i7.flag;
    if t7 and i7.o.nocfg then
        local Y7=nF[t7];
        if Y7~=nil then
            i7:load(Y7);
        end;
    elseif  t7 then
        if not(i7.prof)then
            local Y7=nF[t7];
            i7:load(if Y7==nil then
                i7.def
            else
                Y7);
            end;
            local Y7=i7.bnd;
            if Y7 then
                local x7,a7,B7=PF[t7];
                if type(x7)=="table"then a7,B7=type(x7.k)=="string"and x7.k or nil,(x7.m=="hold"or x7.m=="toggle")and x7.m or nil;
                if i7.kind=="sld"then if type(x7.v)=="number"then Y7.v=i7:rnd(x7.v);
            end;
        end;
    else
        if i7.kind=="sld"then Y7.v=i7.val;
    end;
end;
if Y7.key~=a7 then
    i7:setbind(a7,B7);
elseif  B7 then
    if Y7.mode~=B7 then
        i7:setbind(a7,B7);
    end;
end;
end;
Y7=i7.ind;
if Y7 then
    local PF=lF[t7];
    if type(PF)=="table"then Y7.on=PF.on==true;
    Y7.name=type(PF.n)=="string"and PF.n or"";
else
    Y7.on=i7.o.ind~=nil and i7.o.ind~=false;
    Y7.name=type(i7.o.ind)=="string"and i7.o.ind or"";
end;
end;
end;
end;
lF=cF.profs;
for PF=1,#lF,1 do
    nF=lF[PF];
    WF=CF[nF.id];
    if type(WF)=="table"then nF:load(WF);
else
    nF.data={};
    nF:apply();
end;
end;
U(AF.ui);
vF();
return true;
end;
local function U(AF,nF)local PF=aF({meta={name=AF,modified=Z(),ver=cF.ver},data=nF});
return PF~=nil and NF.write(u(AF),PF);
end;
local function AF(nF)HF.cfg=nF;
NF.write(cF.dir.."/last.txt",nF or"");
end;
local function nF(PF)if type(PF)~="string"then return nil;
elseif  PF==""then return nil;
end;
local lF=BF(PF);
if lF then
else
    local CF,WF=pcall(pF,PF);
    lF=if CF then
        (BF(WF))
    else
        lF;
    end;
    if lF then
        if type(lF.data)=="table"then return lF.data;
    end;
end;
return lF;
end;
local pF={seen={},busy={},get=false,pack=function(PF)local lF=nF(PF);
if type(lF)~="table"then return nil;
elseif  type(lF.flags)~="table"then return nil;
end;
PF={};
for CF,WF in next,lF.flags,nil do
    local t7=cF.fl[CF];
    if t7 then
        if not(t7.o.nocfg)then
            PF[CF]=WF;
        end;
    else
        PF[CF]=WF;
    end;
end;
return aF({data={flags=PF,binds=lF.binds,inds=lF.inds,profs=lF.profs}});
end,fail=function(PF,lF)if PF==404 then
    return"Share code {"..tostring(lF).."} not found";
elseif  PF==429 then
    return"Too many share requests, wait a minute";
elseif  PF==413 then
    return"Config is too big to share";
elseif  PF==400 then
    return"Config can not be shared";
end;
return"Share server is not responding";
end,names=function()local PF,lF={},NF.list(r());
for CF=1,#lF,1 do
    local WF=z(lF[CF],"([^/\\]+)%.json$");
    if WF then
        PF[#PF+1]=WF;
    end;
end;
Q(PF);
return g(PF,"\0");
end
};
cF.export=function(g)return aF({meta={name=HF.cfg or"shared",modified=Z(),ver=cF.ver},data=mF()});
end;
cF.share=function(Z)local g=Z:export();
return g and xF(g)or nil;
end;
cF.import=function(Z,g)Z=nF(g);
if not Z then
    return false;
end;
return hF(Z);
end;
cF.save=function(Z,g)g=e(g or HF.cfg or"default");
g=if g==""then"default"else g;
if U(g,mF())then
    AF(g);
    Z:notify("Saved config {"..g.."}","ok");
    a();
    return true;
end;
return false;
end;
cF.load=function(Z,g)g=e(g);
local PF=nF(NF.read(u(g)));
if not(PF)then
    Z:notify("Config {"..g.."} is broken","bad");
    return false;
end;
hF(PF);
AF(g);
Z:notify("Loaded config {"..g.."}","ok");
a();
return true;
end;
cF.create=function(Z,g,PF)g=e(g);
if g==""then Z:notify("Enter a config name","warn");
return false;
end;
if NF.has(u(g))then
    Z:notify("Config {"..g.."} already exists","warn");
    return false;
end;
PF=z(tostring(PF or""),"^%s*(.-)%s*$")or"";
if PF~=""then if pF.get then
    return false;
end;
local lF,CF=HF.share;
if lF then
    if#PF<=32 then
        pF.get=true;
        local WF,t7,i7=pcall(lF.get,PF);
        pF.get=false;
        if HF.dead then
            return false;
        end;
        local lF=WF and nF(t7)or nil;
        if not(lF)then
            Z:notify(pF.fail(WF and i7,PF),"bad");
            return false;
        end;
        CF=lF;
    else
        CF=(nF(PF));
    end;
else
    CF=(nF(PF));
end;
if not(CF)then
    Z:notify("Share code is invalid","bad");
    return false;
end;
if NF.has(u(g))then
    Z:notify("Config {"..g.."} already exists","warn");
    return false;
end;
hF(CF);
end;
U(g,mF());
AF(g);
Z:notify("Created config {"..g.."}","ok");
a();
return true;
end;
cF.sharecode=function(Z,U)U=e(U);
local g=NF.read(u(U));
if not(g)then
    return nil;
end;
local mF=HF.share;
if not(mF)then
    setclipboard(xF(g));
    Z:notify("Share code for {"..U.."} copied");
    return true;
end;
local hF=pF.seen[U];
if hF then
    if hF.raw==g then
        setclipboard(hF.code);
        Z:notify("Share code {"..hF.code.."} for {"..U.."} copied","ok");
        return hF.code;
    end;
end;
if pF.busy[U]then
    return nil;
end;
hF=pF.pack(g);
if not hF then
    Z:notify("Config {"..U.."} is broken","bad");
    return nil;
end;
pF.busy[U]=true;
local xF,nF,PF=pcall(mF.put,hF);
pF.busy[U]=nil;
if HF.dead then
    return nil;
end;
if(if xF then
    type(nF)~="string"else not xF)or nF==""then Z:notify(pF.fail(xF and PF),"bad");
    return nil;
end;
pF.seen[U]={raw=g,code=nF};
setclipboard(nF);
Z:notify("Share code {"..nF.."} for {"..U.."} copied","ok");
return nF;
end;
cF.delete=function(Z,U)U=e(U);
NF.del(u(U));
if HF.cfg==U then
    AF(nil);
end;
Z:notify("Deleted config {"..U.."}");
a();
end;
cF.rename=function(Z,U,g)U,g=e(U),e(g);
if g==""then return false;
elseif  U==g then
    return false;
elseif  NF.has(u(g))then
    return false;
end;
local mF=BF(NF.read(u(U)));
if not(mF)then
    return false;
end;
if type(mF.meta)=="table"then mF.meta.name=g;
end;
local hF=aF(mF);
if hF then
    if not(NF.write(u(g),hF))then
        return false;
    end;
else
    return false;
end;
NF.del(u(U));
if HF.cfg==U then
    AF(g);
end;
Z:notify("Renamed {"..U.."} to {"..g.."}");
a();
return true;
end;
cF.list=function(Z)local U,g={},NF.list(r());
for mF=1,#g,1 do
    Z=g[mF];
    mF=z(Z,"([^/\\]+)%.json$");
    if mF then
        local z=BF(NF.read(Z));
        local Z,g,hF=z and z.meta,#U+1,{name=mF};
        hF.modified,U[g]=type(Z)=="table"and tostring(Z.modified or"")or"",hF;
    end;
end;
Q(U,function(Z,z)return q(Z.name)<q(z.name);
end);
return U;
end;
cF.current=function(Z)return HF.cfg;
end;
cF.get=function(Z,q)return Z.flags[q];
end;
cF.set=function(Z,q,U,z)local g=Z.fl[q];
if not(g)then
    return nil;
end;
if g.kind=="cpk"then g:set(U,z);
else
    g:set(U);
end;
return g;
end;
cF.el=function(Z,q)return Z.fl[q];
end;
cF.onunload=function(Z,Z)HF.unl[#HF.unl+1]=Z;
end;
local function Z(q,U,z,g,Q)local mF=UF("ImageButton",{Size=A(22,22),BackgroundColor3=YF,BackgroundTransparency=1,LayoutOrder=z,ZIndex=3,Parent=q});
zF(mF,5);
local q=UF("ImageLabel",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(13,13),Image=qF(U),ZIndex=3,Parent=mF},{ImageColor3=Q or"dim"});
b7(mF,g,function()C(mF,{BackgroundTransparency=LF.ctl},0.1);
C(q,{ImageColor3=SF.txt},0.1);
end,function()C(mF,{BackgroundTransparency=1},0.1);
C(q,{ImageColor3=SF[Q or"dim"]},0.1);
end);
return mF,q;
end;
local function q(U,z)local g=z.name;
local Q=HF.cfg==g;
local mF=U:add(30);
local hF=UF("TextLabel",{Position=A(12,0),Size=p(1,-230,1,0),Text=g,FontFace=Q and ZF.b or ZF.s,TextSize=13,TextTruncate=W,ZIndex=2,Parent=mF},{TextColor3=Q and"acc"or"txt"});
UF("TextLabel",{AnchorPoint=B(1,0),Position=p(1,-108,0,0),Size=A(110,30),Text=z.modified~=""and z.modified or"never saved",TextSize=11,TextXAlignment=F.Right,ZIndex=2,Parent=mF},{TextColor3="dim"});
U=UF("Frame",{AnchorPoint=B(1,0.5),Position=p(1,-6,0.5,0),Size=A(0,22),AutomaticSize=v,ZIndex=3,Parent=mF});
QF(U,2,l.Right);
local z,F,xF,AF,nF=Z(U,Q and"save"or"load",1),Z(U,"copy",2),Z(U,"pencil",3),Z(U,"trash",4);
MF(z.MouseButton1Click,function()if Q then
    cF:save(g);
else
    cF:load(g);
end;
end);
MF(F.MouseButton1Click,function()H(cF.sharecode,cF,g);
end);
local Z=false;
MF(AF.MouseButton1Click,function()if Z then
    cF:delete(g);
    return;
end;
Z=true;
C(nF,{ImageColor3=SF.bad},0.12);
cF:notify("Click again to delete {"..g.."}","warn",2.5);
_(2.5,function()if nF.Parent then
    Z=false;
    C(nF,{ImageColor3=SF.dim},0.12);
end;
end);
end);
MF(xF.MouseButton1Click,function()hF.Visible=false;
local Z=UF("TextBox",{Position=A(8,4),Size=p(1,-226,0,22),BackgroundColor3=YF,BackgroundTransparency=LF.ctl,Text=g,TextSize=13,ZIndex=4,Parent=mF});
zF(Z,5);
yF(Z,0.5,SF.acc);
kF(Z,4,4,0,0);
MF(Z.FocusLost,function(U)local z=e(Z.Text);
Z:Destroy();
hF.Visible=true;
if U then
    if z~=""then if z~=g then
        cF:rename(g,z);
    end;
end;
end;
end);
Z:CaptureFocus();
end);
return mF;
end;
local function Z()if not(HF.dead)then
    if pF.names()~=pF.sig then
        a();
    end;
end;
end;
a=function()if HF.dead then
    return;
end;
pF.sig=pF.names();
local U,z=cF:list(),HF.cfgl;
if z then
    z(U);
end;
z=HF.cdd;
if z then
    local g=table.create(#U);
    for Q=1,#U,1 do
        g[Q]=U[Q].name;
    end;
    z.values=g;
    z.val=HF.cfg and y(g,HF.cfg)and HF.cfg or nil;
    z:draw();
end;
end;
h.configs=function(U,z)z=z or{};
local g=U:section({name="Configs"}):blk();
function HF.cfgl(Q)g:clear();
if#Q==0 then
    local H=g:add(30,true);
    UF("TextLabel",{Position=A(12,0),Size=p(1,-24,1,0),Text="No configs yet. Create one on the right.",TextSize=13,TextTruncate=W,Parent=H},{TextColor3="dim"});
    return;
end;
for H=1,#Q,1 do
    q(g,Q[H]);
end;
end;
local q=U:section({name="Create",side=2});
q.tmp=true;
local g=q:input({placeholder="Config name",nosearch=true});
local Q=q:input({placeholder="Share code (optional)",nosearch=true});
q:button({name="Create config",icon="plus",style="primary",cb=function()local q,H=g.val,Q.val;
if cF:create(q,H)then
    g:set("",true);
    Q:set("",true);
end;
end
});
a();
if z.autoload~=false then
    s(function()local q=NF.read(cF.dir.."/last.txt");
    if q then
        if q~=""then if NF.has(u(q))then
            if not(HF.dead)then
                cF:load(q);
            end;
        end;
    end;
end;
end);
end;
return U;
end;
x.configs=function(q,U)q:page("Configs"):configs(U);
return q;
end;
local q,U={"BackgroundColor3","TextColor3","ImageColor3","Color","PlaceholderColor3","ScrollBarImageColor3"},{};
for z=1,#q,1 do
    U[z]="t_"..q[z];
end;
local function z()local g=cF.els;
for Q=1,#g,1 do
    g[Q]:draw();
end;
g=HF.win;
if g then
    for Q=1,#g.tabs,1 do
        g.tabs[Q]:navdraw();
    end;
end;
vF();
a();
end;
cF.settheme=function(g,Q,H)if SF[Q]==nil then
    return;
elseif  typeof(H)~="Color3"then return;
end;
SF[Q]=H;
g=HF.gui;
if g then
    local F=g:GetDescendants();
    for g=1,#F,1 do
        local u=F[g];
        for g=1,#U,1 do
            if u:GetAttribute(U[g])==Q then
                u[q[g]]=H;
            end;
        end;
    end;
end;
z();
end;
f=Z;
end;
local Z={key="polar"};
Z.rk=i:GenerateGUID(false);
local q;
do
    local U=Enum.MouseBehavior.Default;
    local function z(g)local Q,H=pcall(getloadedmodules);
    return Q and type(H)=="table"and y(H,g)~=nil;
end;
local function g()local Q=Z.t;
if Q==nil then
    Q=false;
    local H=O:FindFirstChild("Controllers");
    local O=H and(H:FindFirstChild("CameraController"));
    if O then
        if O:IsA("ModuleScript")then
            if z(O)then
                local z,F=pcall(require,O);
                H=z and type(F)=="table"and F.isForceLockOverrideActive;
                if type(H)=="function"then F,z=pcall(debug.getupvalues,H);
                if F then
                    if type(z)=="table"then local O=Q;
                    for H,H in next,z,nil do
                        if type(H)=="table"then O=H;
                        break;
                    end;
                end;
                Q=O;
            else
            end;
        else
        end;
    else
    end;
else
end;
else
end;
else
end;
Z.t=Q;
else
end;
return Q or nil;
end;
local function O(z)z=z==true;
if Z.on==z then
    return;
end;
Z.on=z;
if HF.modal then
    HF.modal.Visible=z;
end;
local Q=g();
if z then
    if Q then
        Q[Z.key]=true;
    else
        Z.mb,Z.mi=t.MouseBehavior,t.MouseIconEnabled;
    end;
    local z,g=Z.rk,Enum;
    local H,F=g.RenderPriority.Last,function()if Q then
        if Q[Z.key]==nil then
            Q[Z.key]=true;
        end;
    end;
    if t.MouseBehavior~=U then
        t.MouseBehavior=U;
    end;
    if not(t.MouseIconEnabled)then
        t.MouseIconEnabled=true;
    end;
end;
o:BindToRenderStep(z,H.Value,F);
return;
end;
pcall(o.UnbindFromRenderStep,o,Z.rk);
if Q then
    Q[Z.key]=nil;
elseif  Z.mb then
    t.MouseBehavior=Z.mb;
    t.MouseIconEnabled=Z.mi;
end;
Z.mb=nil;
Z.mi=nil;
end;
q=O;
end;
local O,U,z;
do
    local g={off={},rg={},dead={}};
    local function Q(H,F)local u=g.d;
    if H then
        if u then
        else
            u=Instance.new("DepthOfFieldEffect");
            u.Name=i:GenerateGUID(false);
            u.FarIntensity=0;
            u.FocusDistance=0;
            u.InFocusRadius=0.1;
            u.NearIntensity=1;
            u.Enabled=false;
            g.d=u;
        end;
        if g.ni~=F then
            g.ni=F;
            u.NearIntensity=F;
        end;
        if g.on then
            return;
        end;
        g.on=true;
        local H=T:GetChildren();
        for F=1,#H,1 do
            local e=H[F];
            if e:IsA("DepthOfFieldEffect")then
                if e~=u then
                    if e.Enabled then
                        g.off[e]=true;
                        e.Enabled=false;
                    end;
                end;
            end;
        end;
        u.Parent=T;
        u.Enabled=true;
    elseif  g.on then
        g.on=false;
        if u then
            u.Enabled=false;
        end;
        for T in next,g.off,nil do
            if T.Parent then
                T.Enabled=true;
            end;
        end;
        k(g.off);
    end;
end;
local function T(H,F,u,e,W)if g.rg[H]then
    return;
end;
local mF=Instance.new("Part");
mF.Name=i:GenerateGUID(false);
mF.Material=Enum.Material.Glass;
mF.Color=OF;
mF.Transparency=1;
mF.Anchored=true;
mF.CanCollide=false;
mF.CanQuery=false;
mF.CanTouch=false;
mF.CastShadow=false;
mF.Size=Vector3.new(1,1,0.001);
local hF=Instance.new("SpecialMesh");
hF.MeshType=Enum.MeshType.Brick;
hF.Scale=Vector3.new(0,0,0);
hF.Parent=mF;
g.rg[H]={p=mF,m=hF,f=F,ix=u or 3,iy=e or u or 3,v=false,lead=W==true};
end;
local function H(F)local u=g.rg[F];
if u then
    g.rg[F]=nil;
    u.p:Destroy();
end;
end;
local function F(u,e,W)local mF=u:ScreenPointToRay(e,W);
return mF.Origin+mF.Direction*0.001;
end;
local function u(e)local W=workspace.CurrentCamera;
if W then
    if HF.dead then
        return;
    end;
else
    return;
end;
local mF,hF,OF=HF.blur and HF.live,g.dead;
local xF,pF=false;
for AF,nF in next,g.rg,nil do
    local PF=0;
    if AF.Parent then
        if mF then
            if AF.Visible then
                local lF,CF=pcall(nF.f);
                PF=lF and tonumber(CF)or 0;
            else
            end;
        else
        end;
    else
        hF[#hF+1]=AF;
    end;
    OF=if nF.lead then
        w(OF or 0,PF)
    else
        OF;
        local lF=false;
        if PF>(nF.lead and 0.01 or 0.45)then
            local PF,CF=AF.AbsolutePosition,AF.AbsoluteSize;
            local AF,WF,t7,i7=PF.X+nF.ix,PF.Y+nF.iy,PF.X+CF.X-nF.ix,PF.Y+CF.Y-nF.iy;
            if t7-AF>2 then
                if i7-WF>2 then
                    local PF,CF,Y7,x7,a7,B7,R7=true,true,pF or W.CFrame,F(W,AF,WF),F(W,t7,WF),F(W,t7,i7),nF.p;
                    R7.CFrame=CFrame.fromMatrix((x7+B7)/2,Y7.XVector,Y7.YVector,Y7.ZVector);
                    nF.m.Scale=Vector3.new((a7-x7).Magnitude,(a7-B7).Magnitude,0);
                    if R7.Parent~=W then
                        R7.Parent=W;
                    end;
                    lF,xF,pF=PF,CF,Y7;
                else
                end;
            else
            end;
        else
        end;
        if nF.v~=lF then
            nF.v=lF;
            nF.p.Transparency=lF and 0.98 or 1;
        end;
    end;
    for F=#hF,1,-1 do
        H(hF[F]);
        hF[F]=nil;
    end;
    mF,W=OF and OF>0 and OF<0.999 and OF or 1,g.c or 0;
    W=if xF then
        if mF<W then
            mF
        else
            P(mF,W+(tonumber(e)or 0.016666666666666666)*4)
        else
            0;
            g.c=W;
            Q(xF,d(W^2.5*500+0.5)/500);
        end;
        local function H()for F,F in next,g.rg,nil do
            F.p:Destroy();
        end;
        k(g.rg);
        Q(false);
        if g.d then
            g.d:Destroy();
            g.d=nil;
        end;
        g.ni=nil;
        g.c=nil;
    end;
    O,U,z=T,u,H;
end;
local T=TweenInfo.new(0.2,GF,Enum.EasingDirection.Out);
local g=TweenInfo.new(0.18,Enum.EasingStyle.Sine,Enum.EasingDirection.Out);
local function Q(H)local F=HF.hold;
local u=HF.cv;
HF.fn=HF.fn+1;
local e=HF.fn;
if HF.ft then
    HF.ft:Cancel();
    HF.ft=nil;
end;
if F.Parent~=u then
    u.GroupTransparency=H and 1 or 0;
    F.Parent=u;
end;
F.Visible=true;
u.Visible=true;
u.Interactable=H;
local W=G:Create(u,H and T or g,{GroupTransparency=H and 0 or 1});
HF.ft=W;
local function G(T)if HF.dead then
    return;
elseif  HF.fn~=e then
    return;
elseif  T~=oF then
    return;
end;
HF.ft=nil;
F.Visible=H;
F.Parent=HF.gui;
u.Visible=false;
end;
W.Completed:Once(G);
W:Play();
end;
local function G()local T,g=HF.us,HF.gui;
if T then
    if not(g)then
        return;
    end;
else
    return;
end;
local H,F=cF.flags;
if H.ps_fscale and type(H.ps_scale)=="number"then F=H.ps_scale;
else
    local H=g.AbsoluteSize;
    H=if H.Y<=0 then
        workspace.CurrentCamera.ViewportSize
    else
        H;
        local g=HF.hold.Size;
        F=E(P((H.Y-40)/g.Y.Offset,(H.X-40)/g.X.Offset),0.45,1);
    end;
    if HF.sc==F then
        if HF.skd then
            return;
        end;
    end;
    HF.sc=F;
    HF.skd=true;
    T.Scale=F;
    fF(F,HF.hold);
    s(function()local T=HF.pops;
    for g=1,#T,1 do
        T[g]:clampit();
    end;
end);
end;
cF.toggle=function(T,g)if HF.dead then
    return;
elseif  not(HF.root)then
    return;
end;
g=if g==nil then
    not HF.open
else
    g;
    if g==HF.open then
        return;
    end;
    HF.open=g;
    N.hh.Visible=g;
    R.hh.Visible=g;
    if I.hh then
        I.hh.Visible=g;
    end;
    if not(g)then
        S(true);
        D7();
        T=HF.listen;
        if T then
            HF.listen=nil;
            T.lst=false;
            T:draw();
        end;
        local T=t:GetFocusedTextBox();
        if T then
            local H=HF.gui;
            if T:IsDescendantOf(H)then
                T:ReleaseFocus();
            end;
        end;
    end;
    q(g);
    Q(g);
    h7();
    vF();
    if g then
        f();
    end;
    j();
    if g then
        s(function()local T=HF.win;
        if T then
            if HF.open then
                T:barhl(false);
            end;
        end;
    end);
end;
end;
cF.phone=function(T,T)T=T==true;
if HF.dead then
    return;
elseif  HF.ph==T then
    return;
end;
HF.ph=T;
if HF.mobv then
    if HF.mobo==nil then
        HF.mobv(T);
    end;
end;
S();
iF();
end;
local function T()HF.prefs=BF(NF.read(cF.dir.."/prefs.json"))or{};
end;
eF=function()if HF.pst then
    return;
end;
HF.pst=true;
_(0.5,function()HF.pst=false;
if HF.dead then
    return;
end;
local g=cF.flags;
local function Q(H)if not(H)then
    return nil;
end;
local _=O7(H);
return{_.X.Scale,_.X.Offset,_.Y.Scale,_.Y.Offset};
end;
local H,_={},HF.pads;
if type(_)=="table"then for s,F in next,_,nil do
    H[s]=F;
end;
end;
_=cF.els;
for s=1,#_,1 do
    local F=_[s];
    local _,s=F.pd,F.flag;
    if _ then
        if s then
            if not(F.tmp)then
                if _.on or _.sz~=100 or _.rd~=100 or _.nm~=""or _.pos then
                    H[s]={o=_.on,s=_.sz,r=_.rd,n=_.nm,p=_.pos};
                else
                    H[s]=nil;
                end;
            end;
        end;
    end;
end;
HF.pads=H;
NF.write(cF.dir.."/prefs.json",aF({key=g.ps_key,acc=typeof(g.ps_acc)=="Color3"and dF(g.ps_acc)or nil,blur=g.ps_blur,op=g.ps_op,fscale=g.ps_fscale,scale=g.ps_scale,wm=g.ps_wm,wms=g.ps_wms,kb=g.ps_kb,spec=g.ps_spec,logs=g.ps_logs,pads=H,size=HF.hold and{HF.hold.Size.X.Offset,HF.hold.Size.Y.Offset},mob=Q(HF.mob),kbp=Q(N.g),wmp=Q(R.g),spp=Q(I.g)})or"{}");
end);
end;
local function g(Q)if type(Q)=="table"then if#Q==4 then
    return p(tonumber(Q[1])or 0,tonumber(Q[2])or 0,tonumber(Q[3])or 0,tonumber(Q[4])or 0);
end;
end;
return nil;
end;
local function Q()local H=HF.root;
if H then
    H.BackgroundTransparency=HF.bgt;
end;
for H,_ in next,HF.hbg,nil do
    if H.Parent then
        H.BackgroundTransparency=P(HF.bgt+(tonumber(_)or 0),0.9);
    else
        HF.hbg[H]=nil;
    end;
end;
end;
h.settings=function(h)local P=HF.prefs or{};
I7(HF.mk,HF.mkey);
local H=h:section({name="Menu"});
H:keybind({name="Menu key",flag="ps_key",nocfg=true,nonone=true,nomouse=true,default=HF.mkey,onpress=function()cF:toggle();
end,cb=function(_)HF.mkey=_;
eF();
end
});
H:colorpicker({name="Accent color",flag="ps_acc",nocfg=true,default=SF.acc,cb=function(_)cF:settheme("acc",_);
eF();
end
});
H:toggle({name="Background blur",flag="ps_blur",nocfg=true,default=HF.blur,cb=function(_)HF.blur=_;
eF();
end
});
H:slider({name="Background opacity",flag="ps_op",nocfg=true,min=50,max=100,suffix="%",default=d((1-HF.bgt)*100+0.5),cb=function(_)HF.bgt=1-_/100;
Q();
eF();
end
});
local Q=H:toggle({name="Custom scale",flag="ps_fscale",nocfg=true,default=P.fscale==true,cb=function()G();
eF();
end
});
Q:slider({flag="ps_scale",nocfg=true,release=true,min=0.5,max=1.5,dec=2,suffix="x",sw=64,default=tonumber(P.scale)or 1,cb=function()G();
eF();
end
}):dep(Q);
Q=h:section({name="Overlay",side=2});
Q:toggle({name="Watermark",flag="ps_wm",nocfg=true,default=R.on,cb=function(P)R.on=P;
A7(R.g,P);
eF();
end
}):dropdown({flag="ps_wms",nocfg=true,multi=true,values=K,default=R.show,w=112,cb=function(P)R.show=P;
L();
eF();
end
});
Q:toggle({name="Keybind list",flag="ps_kb",nocfg=true,default=N.on,cb=function(P)N.on=P;
vF();
eF();
end
});
if I.use then
    Q:toggle({name="Spectator list",flag="ps_spec",nocfg=true,default=I.on,cb=function(P)I.on=P;
    j();
    eF();
end
});
end;
Q:toggle({name="Event logs",flag="ps_logs",nocfg=true,default=c.on,cb=function(j)c.on=j;
eF();
end
});
Q:button({name="Reset overlay",icon="refresh",cb=function()T7(N.g,HF.kbd);
T7(R.g,HF.wmd);
if I.g then
    T7(I.g,HF.spd);
end;
eF();
end
});
Q:button({name="Unload",icon="power",style="danger",cb=function()cF:unload();
end
});
G();
return h;
end;
x.settings=function(j)j:page("Settings"):settings();
return j;
end;
local function j(h,x,P,L)MF(h.InputBegan,function(h)local Q=h.UserInputType;
if FF(Q)then
    if P then
        if not(P())then
            return;
        end;
    end;
else
    return;
end;
local P=Q==bF and sF(h)or _F();
local Q=O7(x);
m7(function(H)local _=H-P;
T7(x,p(Q.X.Scale,Q.X.Offset+d(_.X+0.5),Q.Y.Scale,Q.Y.Offset+d(_.Y+0.5)));
end,L,nil,h);
end);
end;
local function h(x,P)MF(x.InputBegan,function(x)local L=x.UserInputType;
if not(FF(L))then
    return;
end;
local Q=L==bF and sF(x)or _F();
local L=P.Size;
m7(function(H)local _,s=(H-Q)/IF(),workspace.CurrentCamera.ViewportSize/IF();
P.Size=A(E(L.X.Offset+_.X,680,w(680,s.X-40)),E(L.Y.Offset+_.Y,400,w(400,s.Y-40)));
end,function()eF();
end,nil,x);
end);
end;
local function x()local P,L=pcall(t.GetPlatform,t);
if P then
    if typeof(L)=="EnumItem"then if L~=Enum.Platform.None then
        return L==Enum.Platform.IOS or L==Enum.Platform.Android;
    end;
end;
end;
return t.TouchEnabled and not t.MouseEnabled;
end;
local function P(L,Q)local H,_=RF(cF.dir.."/assets/astolfo.png",L.mobimg or"https://cdn3.emoji.gg/emojis/3859-astolfowink.png",1000),t.TouchEnabled and 46 or 52;
local s,F=HF.gui.AbsoluteSize,L.mobile;
F=if F==nil then
    HF.ph==true
else
    F;
    local L=UF("ImageButton",{Size=A(_,_),Position=g(Q.mob)or A(16,d(w(s.Y,400)*0.3)),Image=H or qF("code"),ImageTransparency=1,ZIndex=30,Visible=false,Parent=HF.gui});
    local Q,H=UF("UIScale",{Parent=L}),0;
    function HF.mobv(s)H+=1;
    local u=H;
    if s then
        L.Visible=true;
        C(L,{ImageTransparency=0},0.2,GF);
    elseif  L.Visible then
        C(L,{ImageTransparency=1},0.2,GF).Completed:Once(function(s)if s==oF then
            if H==u then
                L.Visible=false;
            end;
        end;
    end);
end;
end;
MF(L.InputBegan,function(H)local s=H.UserInputType;
if not(FF(s))then
    return;
end;
local u=s==bF and sF(H)or _F();
local s,e=L.Position,false;
C(Q,{Scale=0.9},0.08,GF);
m7(function(W)local mF=W-u;
if not(e)then
    if mF.Magnitude<6 then
        return;
    end;
end;
e=true;
W=HF.gui.AbsoluteSize;
L.Position=A(E(s.X.Offset+mF.X,0,w(0,W.X-_)),E(s.Y.Offset+mF.Y,0,w(0,W.Y-_)));
end,function(_)C(Q,{Scale=1},0.16);
if e then
    eF();
elseif  _ then
    cF:toggle();
end;
end,nil,H);
end);
if F then
    HF.mobv(true);
end;
return L;
end;
cF.window=function(L,Q)Q=Q or{};
L=TF.polar_lib;
if L then
    if L~=cF then
        if type(L.unload)=="function"then pcall(L.unload,L);
    end;
end;
end;
TF.polar_lib=cF;
cF.dir=Q.folder or cF.dir;
HF.brand=Q.title or"polar";
HF.share=type(Q.share)=="table"and type(Q.share.put)=="function"and type(Q.share.get)=="function"and Q.share or nil;
NF.dir(cF.dir);
NF.dir(r());
NF.dir(cF.dir.."/fonts");
NF.dir(cF.dir.."/assets");
if Q.font~=false then
    XF(cF.dir.."/fonts",Q.font);
end;
EF(cF.dir.."/assets");
T();
L=HF.prefs;
HF.pads=type(L.pads)=="table"and L.pads or{};
HF.ph=x();
HF.mobo=Q.mobile;
local T=wF(L.acc);
if T then
    SF.acc=T;
end;
HF.blur=L.blur~=false;
if tonumber(L.op)then
    HF.bgt=E(1-tonumber(L.op)/100,0,0.5);
end;
R.on=L.wm~=false;
if type(L.wms)=="table"then T={};
for x=1,#L.wms,1 do
    local E=L.wms[x]=="Name"and"User"or L.wms[x];
    if y(K,E)then
        if not(y(T,E))then
            T[#T+1]=E;
        end;
    end;
end;
R.show=T;
end;
R.title=Q.script or HF.brand;
N.on=L.kb~=false;
I.on=L.spec~=false;
I.use=Q.spectators==true;
c.on=L.logs~=false;
T=Q.key;
T=if typeof(T)=="EnumItem"then T.Name
else
    T;
    HF.mkey=type(L.key)=="string"and L.key or T or"Insert";
    T=UF("ScreenGui",{Name=i:GenerateGUID(false),IgnoreGuiInset=true,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=10000,AutoLocalize=false});
    HF.gui=T;
    M7(T);
    HF.probe=UF("Frame",{Size=A(0,0),Parent=T});
    HF.cv=UF("CanvasGroup",{Size=M(1,1),GroupTransparency=1,Visible=false,ZIndex=5,Parent=T});
    local K=type(L.size)=="table"and L.size or Q.size or{780,470};
    local i=UF("Frame",{Size=A(w(680,d(tonumber(K[1])or 780)),w(400,d(tonumber(K[2])or 470))),Visible=false,ZIndex=5,Parent=T});
    HF.hold=i;
    HF.sc=1;
    HF.us=UF("UIScale",{Parent=i});
    o7(i,10,0);
    K=UF("Frame",{Size=M(1,1),BackgroundTransparency=HF.bgt,ZIndex=1,Parent=i},{BackgroundColor3="bg"});
    HF.root=K;
    zF(K,10);
    yF(K,LF.edge);
    KF(K);
    O(K,function()if not(i.Visible)then
        return 0;
    end;
    local O=HF.cv;
    if i.Parent==O then
        return O.Visible and 1-O.GroupTransparency or 0;
    end;
    return 1;
end,3,3,true);
local O=UF("Frame",{Size=p(1,0,0,40),Parent=K});
local x=UF("Frame",{Size=M(1,1),ClipsDescendants=true,ZIndex=0,Parent=O});
zF(UF("Frame",{Size=p(1,0,1,12),BackgroundColor3=YF,BackgroundTransparency=0.976,ZIndex=0,Parent=x}),10);
x=UF("TextButton",{Size=M(1,1),ZIndex=0,Parent=O});
UF("Frame",{Position=A(0,40),Size=p(1,0,0,1),BackgroundColor3=YF,BackgroundTransparency=LF.line,Parent=K});
local E=UF("Frame",{Position=A(14,0),Size=A(0,40),AutomaticSize=v,ZIndex=2,Parent=O});
QF(E,8);
if Q.logo then
    local w=Q.logo;
    w=if type(w)=="string"then if J(w,"^https?://")then
        RF(cF.dir.."/assets/logo.png",w,100)
    else
        w
    else
        w;
        UF("ImageLabel",{Size=A(Q.logow or 24,24),Image=qF(w),LayoutOrder=1,Parent=E});
    else
        UF("TextLabel",{Size=A(0,40),AutomaticSize=v,Text=HF.brand,FontFace=ZF.b,TextSize=15,LayoutOrder=1,Parent=E});
    end;
    UF("Frame",{Size=A(4,1),LayoutOrder=2,Parent=E});
    local w=UF("ImageButton",{Size=A(24,24),BackgroundColor3=YF,BackgroundTransparency=LF.ctl,LayoutOrder=3,Parent=E});
    zF(w,6);
    yF(w,LF.ctle);
    local r=UF("ImageLabel",{AnchorPoint=B(0.5,0.5),Position=M(0.5,0.5),Size=A(13,13),Image=qF("save"),Parent=w},{ImageColor3="dim"});
    b7(w,nil,function()C(w,{BackgroundTransparency=LF.ctlh},0.12);
    C(r,{ImageColor3=SF.txt},0.12);
end,function()C(w,{BackgroundTransparency=LF.ctl},0.12);
C(r,{ImageColor3=SF.dim},0.12);
end);
MF(w.MouseButton1Click,function()cF:save();
end);
local w=VF(E);
w.tmp=true;
HF.cdd=w:dropdown({par=E,lo=4,auto=true,h=24,none=true,empty="No config",values={},cb=function(r)if r then
    if r~=HF.cfg then
        cF:load(r);
    end;
end;
end
});
w=UF("Frame",{AnchorPoint=B(1,0),Position=p(1,-16,0,0),Size=A(0,40),AutomaticSize=v,ZIndex=2,Parent=O});
QF(w,0,l.Right);
local r,J=UF("Frame",{Position=A(0,41),Size=p(1,0,1,-89),Parent=K}),UF("Frame",{AnchorPoint=B(0.5,1),Position=p(0.5,0,1,-9),Size=A(0,32),AutomaticSize=v,BackgroundColor3=YF,BackgroundTransparency=LF.card,ZIndex=3,Parent=K});
JF(J);
yF(J,LF.edge);
kF(J,3,3,3,3);
local y=UF("Frame",{Size=A(0,26),BackgroundColor3=YF,BackgroundTransparency=LF.tab,ZIndex=3,Parent=J});
JF(y);
local H=UF("Frame",{Size=A(0,26),AutomaticSize=v,ZIndex=4,Parent=J});
QF(H,2);
HF.pl=UF("Frame",{Size=M(1,1),ZIndex=50,Parent=i});
HF.modal=UF("TextButton",{Modal=true,Size=A(0,0),Visible=false,Parent=T});
local _=UF("ImageButton",{AnchorPoint=B(1,1),Position=p(1,-6,1,-6),Size=A(11,11),Image=qF("grip"),ZIndex=10,Parent=K},{ImageColor3="faint"});
K7(_,nil,"ImageColor3",SF.faint,SF.sub);
h(_,i);
j(x,i);
_,x=Y:GetGuiInset(),workspace.CurrentCamera.ViewportSize.Y;
local function h()return HF.open;
end;
HF.kbd=A(16,d(x*0.34));
HF.wmd=p(1,-16,0,_.Y+10);
rF(T,g(L.kbp)or HF.kbd);
uF(T,g(L.wmp)or HF.wmd);
j(N.hh,N.g,h,eF);
j(R.hh,R.g,h,eF);
if I.use then
    HF.spd=p(1,-16,0,d(x*0.34));
    S7(T,g(L.spp)or HF.spd);
    j(I.hh,I.g,h,eF);
end;
A7(R.g,R.on);
c.f=UF("Frame",{AnchorPoint=B(0.5,0),Position=M(0.5,0.64),Size=A(0,0),AutomaticSize=V,ZIndex=20,Parent=T});
gF(c.f,8,l.Center);
local j,h,Y=0,0,0;
HF.md:add(o.Heartbeat:Connect(function(p)h+=1;
j+=p;
if j>=0.5 then
    HF.fps=d(h/j+0.5);
    j,h=0,0;
    n();
    if HF.open then
        Y+=1;
        if Y>=2 then
            Y=0;
            f();
        end;
    end;
end;
end));
HF.md:add(o.PreRender:Connect(U));
HF.md:add(t.InputBegan:Connect(tF));
HF.md:add(t.InputEnded:Connect(DF));
HF.md:add(t.InputChanged:Connect(jF));
HF.md:add(t.WindowFocusReleased:Connect(X));
HF.md:add(T:GetPropertyChangedSignal("AbsoluteSize"):Connect(G));
HF.md:add(i:GetPropertyChangedSignal("Size"):Connect(G));
HF.mk={bdown=function()cF:toggle();
end,bup=function()end
};
N7(HF.mk,HF.mkey);
x=setmetatable({tabs={},top=O,tl=E,tr=w,body=r,root=K,bw=J,bhl=y,bls=H,nn=0},b);
HF.win=x;
if protect_gui then
    protect_gui(T);
end;
T.Parent=gethui();
HF.mob=P(Q,L);
a();
G();
L,K=T.AbsoluteSize,i.Size;
L=if L.X<=0 then
    workspace.CurrentCamera.ViewportSize
else
    L;
    i.Position=A(d((L.X-K.X.Offset*HF.sc)/2),d((L.Y-K.Y.Offset*HF.sc)/2));
    HF.open=false;
    HF.live=true;
    cF:toggle(true);
    return x;
end;
cF.unload=function(j)if HF.dead then
    return;
end;
S(true);
D7();
q(false);
z();
HF.dead=true;
HF.live=false;
HF.listen=nil;
HF.tg=nil;
if HF.ft then
    HF.ft:Cancel();
    HF.ft=nil;
end;
HF.md:clean();
if HF.gui then
    HF.gui:Destroy();
end;
local h=HF.unl;
for b=1,#h,1 do
    pcall(h[b]);
end;
k(h);
k(j7);
k(G7);
k(p7);
k(N.rows);
k(HF.bmap);
k(HF.pops);
k(j.els);
k(j.fl);
k(j.flags);
k(j.profs);
HF.gui=nil;
HF.root=nil;
HF.hold=nil;
HF.pl=nil;
HF.win=nil;
HF.us=nil;
HF.mk=nil;
HF.probe=nil;
HF.cv=nil;
HF.mob=nil;
HF.mobv=nil;
HF.modal=nil;
HF.cdd=nil;
HF.cfgl=nil;
HF.share=nil;
N.g,N.f,N.hh=nil,nil,nil;
I.g,I.f,I.hh=nil,nil,nil;
k(I.rows);
k(I.list);
R.g,R.f,R.nl,R.hh,R.p2=nil,nil,nil,nil,nil;
R.v,R.n={},0;
c.f=nil;
k(c.l);
Z.t=nil;
function a()end;
if TF.polar_lib==j then
    TF.polar_lib=nil;
end;
end;
return cF;
end;
D.e=function()local j,h,b=D.load("a"),D.load("c"),D.load("d");
local K=b:window({title="shitaro crack by boars",script="shitaro.lol",folder="shitaroblox",key="Insert",spectators=true,share={put=h.share_put,get=h.share_get}});
h={lib=b,win=K,tabs={aim=K:tab({name="aim",icon="crosshair"}),trigger=K:tab({name="trigger",icon="trigger"}),visuals=K:tab({name="visuals",icon="eye"}),misc=K:tab({name="misc",icon="gear"}),skins=K:tab({name="skins",icon="skins"})},finish=function()local S=b.els;
for o=1,#S,1 do
    S[o]:fire();
end;
S=K:tab({name="settings",icon="sliders"});
S:page("menu"):settings();
S:page("configs"):configs();
end
};
b:onunload(j.release);
j.teardown(function()b:unload();
end);
return h;
end;
D.f=function()local j=table.create;
local h=table.clear;
local b,K=table.move,{trim=function(S,o)for t=#S,o+1,-1 do
    S[t]=nil;
end;
return S;
end,drop=function(S,o)local t=#S;
S[o]=S[t];
S[t]=nil;
end
};
K.copy_with=function(S,o,t)local G=#o;
b(o,1,G,1,S);
if t~=nil then
    G+=1;
    S[G]=t;
else
end;
return K.trim(S,G);
end;
local S={};
S.__index=S;
S.new=function(o)return setmetatable({items=j(o or 8),head=1,tail=0},S);
end;
S.count=function(j)return j.tail-j.head+1;
end;
S.push=function(j,o)local t=j.tail+1;
j.tail=t;
j.items[t]=o;
return o;
end;
S.peek=function(j)if j.head>j.tail then
    return nil;
end;
return j.items[j.head];
end;
S.shift=function(j)local o=j.head;
if o>j.tail then
    return nil;
end;
local t=j.items;
local G=t[o];
t[o]=nil;
j.head=o+1;
if j.head>j.tail then
    j.head=1;
    j.tail=0;
elseif  o>64 then
    local i=j.tail-o;
    b(t,o+1,j.tail,1);
    K.trim(t,i);
    j.head=1;
    j.tail=i;
end;
return G;
end;
S.remove=function(j,o)local t=j.items;
b(t,o+1,j.tail,o);
t[j.tail]=nil;
j.tail=j.tail-1;
if j.head>j.tail then
    j.head=1;
    j.tail=0;
end;
end;
S.reset=function(j)h(j.items);
j.head=1;
j.tail=0;
end;
K.queue=S;
local j={};
j.__index=j;
j.new=function(h,b)return setmetatable({items={},create=h,hide=b,count=0,used=0},j);
end;
j.open=function(h)h.used=0;
end;
j.next=function(h)local b=h.used+1;
h.used=b;
local S=h.items[b];
if S==nil then
    S=h.create();
    if S==nil then
        h.used=b-1;
        return nil;
    end;
    h.items[b]=S;
    if b>h.count then
        h.count=b;
    end;
else
end;
return S;
end;
j.close=function(h)local b=h.hide;
if not(b)then
    return;
end;
local S=h.items;
for o=h.used+1,h.count,1 do
    local h=S[o];
    if h~=nil then
        b(h);
    end;
end;
end;
j.purge=function(h,b)local S=h.items;
for o=h.count,1,-1 do
    local t=S[o];
    S[o]=nil;
    if t~=nil then
        if b then
            b(t);
        end;
    end;
end;
h.count=0;
h.used=0;
end;
K.pool=j;
return K;
end;
D.g=function()local j,h=D.load("b"),D.load("a");
local b=j.storage;
local K=j.workspace;
local S=j.players;
local o,t,G,i,Y,O,T,x,p,A=os.clock,{version=0},{},0,{},{},{},{},{};
local M={GetAttribute=function(a,B)return rawget(a,"folder"):GetAttribute(B);
end,GetAttributes=function(a)return rawget(a,"folder"):GetAttributes();
end,GetAttributeChangedSignal=function(a,B)return rawget(a,"folder"):GetAttributeChangedSignal(B);
end
};
local function a(B,N)return B:IsA("Model")and B:GetAttribute("Bot")==true and B:GetAttribute("CombatantId")==N;
end;
local function B(N,I,R,n)if not(N)then
    return R,n;
end;
local E=N:GetChildren();
for d=1,#E,1 do
    N=E[d];
    if a(N,I)then
        d=(N:GetAttribute("Dead")~=true and 2 or 0)+(N:IsDescendantOf(K)and 1 or 0);
        if d>n then
            n,R=d,N;
        else
        end;
    else
    end;
end;
return R,n;
end;
local function N(I)local R=rawget(I,"folder"):GetAttribute("CombatantId");
if R==nil then
    return nil;
end;
local n=rawget(I,"m");
if n then
    if n.Parent then
        if n:GetAttribute("Dead")~=true then
            if n:IsDescendantOf(K)then
                if a(n,R)then
                    return n;
                end;
            end;
        end;
    end;
end;
local a=o();
if a<(rawget(I,"next")or 0)then
    return n and n.Parent and n or nil;
end;
rawset(I,"next",a+0.1);
a,n=B(K:FindFirstChild("Characters"),R,nil,-1);
a=if n<3 then
    B(b:FindFirstChild("_PVS_CulledCharacters"),R,a,n)
else
    a;
    rawset(I,"m",a);
    return a;
end;
local K={__index=function(o,a)local B=M[a];
if B then
    return B;
end;
B=rawget(o,"folder");
if a=="Character"then return N(o);
elseif  a=="Parent"then return B.Parent~=nil and S or nil;
elseif  a=="Name"or a=="DisplayName"then local S=B:GetAttribute("DisplayName");
return type(S)=="string"and S or B.Name;
elseif  a=="UserId"then local S=B:GetAttribute("UserId");
return tonumber(S)or S;
elseif  a=="avatar"then return B:GetAttribute("AvatarUserId");
end;
return nil;
end,__tostring=function(S)return"npc:"..tostring(rawget(S,"folder").Name);
end
};
local function S()i=0;
table.clear(O);
table.clear(T);
for o,M in Y,nil,nil do
    i+=1;
    G[i]=M;
    local a=o:GetAttribute("ActorId");
    if a~=nil then
        O[a]=M;
    end;
    a=o:GetAttribute("UserId");
    if a~=nil then
        T[a]=M;
        o=tonumber(a);
        if o then
            T[o]=M;
        end;
    end;
end;
local o,M=#G,i;
for a=o,M+1,-1 do
    G[a]=nil;
end;
t.version=t.version+1;
end;
local function o(M)if M:IsA("Folder")then
    if Y[M]then
        return;
    end;
else
    return;
end;
local a=setmetatable({folder=M},K);
Y[M]=a;
S();
h.connect(M:GetAttributeChangedSignal("ActorId"),S);
for M=1,#x,1 do
    pcall(x[M],a);
end;
end;
local function M(a)local B=Y[a];
if not(B)then
    return;
end;
Y[a]=nil;
S();
for S=1,#p,1 do
    pcall(p[S],B);
end;
end;
local function S(a)if A==a then
    return;
end;
A=a;
h.connect(a.ChildAdded,o);
h.connect(a.ChildRemoved,M);
local A=a:GetChildren();
for M=1,#A,1 do
    o(A[M]);
end;
end;
t.list=function()local o=i;
return G,o;
end;
t.is=function(o)return type(o)=="table"and getmetatable(o)==K;
end;
t.actor=function(K)return K~=nil and O[K]or nil;
end;
t.key=function(K)if K==nil then
    return nil;
end;
return T[K]or T[tonumber(K)or K];
end;
t.on=function(K,o)if K then
    x[#x+1]=K;
end;
if o then
    p[#p+1]=o;
end;
end;
j=b:FindFirstChild("Combatants");
if j then
    S(j);
end;
h.connect(b.ChildAdded,function(j)if j.Name=="Combatants"then if j:IsA("Folder")then
    S(j);
end;
end;
end);
h.teardown(function()table.clear(Y);
table.clear(O);
table.clear(T);
table.clear(x);
table.clear(p);
table.clear(G);
i=0;
end);
return t;
end;
D.h=function()local j,h,b,K=D.load("b"),D.load("f"),D.load("a"),D.load("g");
local S=j.players;
local o,t,G,i=h.trim,{},0,true;
local h=-1;
local function Y()i=true;
end;
local function O()i=true;
task.defer(Y);
end;
b.connect(S.PlayerAdded,Y);
b.connect(S.PlayerRemoving,O);
j={all=function()local Y,O=i;
if Y then
    O=Y;
else
    local T=h;
    O=T~=K.version;
end;
if O then
    i=false;
    h=K.version;
    Y=S:GetPlayers();
    local h=#Y;
    for S=1,h,1 do
        t[S]=Y[S];
    end;
    local S,Y=K.list();
    for K=1,Y,1 do
        h+=1;
        t[h]=S[K];
    end;
    o(t,h);
    G=h;
end;
O=G;
return t,O;
end,reset=function()o(t,0);
G,i=0,true;
end
};
b.teardown(j.reset);
return j;
end;
D.i=function()return{vis=true,aim=false,mem=30,age=0.3,err=24,peek=0.25};
end;
D.j=function()local j=D.load("b").storage;
local function h(...)local b=j;
for j=1,select("#",...),1 do
    local K,S=pcall(b.WaitForChild,b,select(j,...),5);
    if K then
        if not(S)then
            return nil;
        end;
    else
        return nil;
    end;
    b=S;
end;
local j,K=pcall(require,b);
if j then
    return K;
end;
return nil;
end;
local j={weapon=h("Components","Weapon"),bullet=h("Components","Weapon","Classes","Bullet"),grenade=h("Components","Grenade"),raycast=h("Shared","Raycast"),ray_ignore=h("Components","Common","GetRayIgnore"),remotes=h("Database","Security","Remotes"),camera=h("Controllers","CameraController"),local_char=h("Controllers","CharacterController","LocalCharacter"),inventory=h("Controllers","InventoryController"),data=h("Controllers","DataController"),hints=h("Controllers","HintController"),spectate=h("Controllers","SpectateController"),runstep=h("Controllers","RunServiceController"),pose=h("Components","Common","CharacterPose"),char_velocity=h("Components","Common","GetCharacterVelocity"),char_resolver=h("Components","Common","CharacterResolver"),skin_info=h("Components","Common","GetResolvedSkinInformation"),weapon_props=h("Components","Common","GetWeaponProperties"),skins=h("Database","Components","Libraries","Skins"),buy_area=h("Database","Components","Common","IsInBuyArea"),buy_menu=h("Interface","Screens","Gameplay","Middle","BuyMenu"),defuse_ui=h("Interface","Screens","Gameplay","Middle","DefuseBomb"),crosshair=h("Interface","Screens","Gameplay","Middle","Crosshair"),mv_runtime=h("MovementV2","Client","Runtime"),constants=h("Database","Custom","Constants"),nade_sim=h("Shared","GrenadeSimulator"),kinematics=h("MovementV2","RuntimeKinematics"),snap_codec=h("MovementV2","RemoteSnapshotCodec"),root_frame=h("MovementV2","RootFrame"),viewmodel=h("Classes","WeaponComponent","Classes","Viewmodel"),character=h("Classes","Character"),flash_fx=h("Components","Common","VFXLibary","FlashEffect"),smoke_fx=h("Components","Common","VFXLibary","CreateVoxelSmoke"),tracer_fx=h("Components","Common","VFXLibary","CreateTracer"),vm_flash=h("Components","Common","VFXLibary","CreateMuzzleFlash","Camera"),emit_fx=h("Components","Common","VFXLibary","CreateMuzzleFlash","EmitParticles"),tp_model=h("Controllers","Observers","Players","Components","CreateWeaponModel"),platform=h("Components","Common","GetUserPlatform"),mobile_shoot=h("Controllers","MobileAutoShootController"),hit_flinch=h("Controllers","CharacterController","HitFlinch")};
local h,b=j.weapon,j.bullet;
j.fire_ready=type(h)=="table"and type(h.shoot)=="function";
j.legit_ready=type(b)=="table"and type(j.raycast)=="table"and type(j.ray_ignore)=="function";
return j;
end;
D.k=function()local j,h,b=D.load("b"),D.load("j"),D.load("g");
local K=j.lp;
local S=j.workspace;
local o,t=j.storage,h.kinematics;
local G=Vector3.zero;
local i=Vector3.new;
local Y=math.min;
local O=math.max;
local T,x,p=math.atan2,{["Counter-Terrorists"]=true,Terrorists=true},{run=19.5,walk=0.52,duck=0.34,scope=0.6};
h=o:FindFirstChild("MovementV2");
h=h and(h:FindFirstChild("SpeedProfile"));
if h then
    if h:IsA("ModuleScript")then
        j,o=pcall(require,h);
        if j then
            if type(o)=="table"then if type(o.TopSpeed)=="number"then if o.TopSpeed>0 then
                p.run=o.TopSpeed;
            end;
        end;
        if type(o.WalkModifier)=="number"then if o.WalkModifier>0 then
            p.walk=o.WalkModifier;
        end;
    end;
    if type(o.CrouchModifier)=="number"then if o.CrouchModifier>0 then
        p.duck=o.CrouchModifier;
    end;
end;
end;
end;
end;
end;
local j={spd=p,slots={}};
local h=j.slots;
local function o(A)local M=A.LookVector;
return T(-M.X,-M.Z);
end;
local function T(A,M)if t then
    if type(t.getVelocity)=="function"then local a,B=pcall(t.getVelocity,A,M);
    if a then
        if typeof(B)=="Vector3"then return B;
    end;
end;
end;
end;
return M.AssemblyLinearVelocity;
end;
local function t(A)if typeof(A)~="Vector3"then return G;
end;
return i(A.X,0,A.Z);
end;
j.slot=function(i)local A=h[i];
if A then
else
    A={plr=i,mode="none",pos=nil,at=0,hit=0,vel=G,yaw=0,err=0,gen=nil,live=nil,cur=nil,cerr=0,ghost=nil,stand=nil,duck=nil,snap=0,spos=nil,svel=G,syaw=0,dk=0,void=false,seen=nil,peek=0};
    h[i]=A;
end;
return A;
end;
j.drop=function(i)h[i]=nil;
end;
j.frozen=function()return S:GetAttribute("GameState")=="Buy Period";
end;
j.who=function(i)return typeof(i)=="Instance"or b.is(i);
end;
local function b(i)return i:GetAttribute("CharacterGeneration")or i:GetAttribute("Generation");
end;
j.dead=function(i)if i:GetAttribute("Dead")~=false then
    return true;
end;
local A=i:GetAttribute("Health");
if type(A)=="number"then if A<=0 then
    return true;
end;
end;
local M=i.Character;
if M then
    if M:GetAttribute("Dead")==true then
        return true;
    end;
    A=M:GetAttribute("Health");
    if type(A)=="number"then if A<=0 then
        return true;
    end;
end;
end;
A=h[i];
return A~=nil and A.died~=nil and os.clock()-A.died<2 and A.died_gen==b(i);
end;
j.kill=function(h)h.died=os.clock();
h.died_gen=b(h.plr);
h.mode="none";
h.live=nil;
end;
j.enemy=function(h)if h==K then
    return false;
elseif  not(j.who(h))then
    return false;
end;
local i=h:GetAttribute("Team");
if not(x[i])then
    return false;
end;
if S:GetAttribute("Gamemode")=="Deathmatch"then return true;
end;
return i~=K:GetAttribute("Team");
end;
j.shown=function(h)local K=h.Character;
if K then
    if K.Parent then
        if not(K:IsDescendantOf(S))then
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
if K:GetAttribute("Dead")==true then
    return nil;
elseif  K:GetAttribute("ClientCharacterPresentationVisible")==false then
    return nil;
end;
h=K:FindFirstChild("HumanoidRootPart");
if h then
    if not(h:IsA("BasePart"))then
        return nil;
    end;
else
    return nil;
end;
return K,h;
end;
j.spawn=function(h,K,S)local i=h.plr;
local x,A,M=i:GetAttribute("PresentationSpawnPosition"),i:GetAttribute("PresentationSpawnYaw"),1;
h.stand=nil;
h.duck=nil;
h.void=false;
h.seen=nil;
if S then
    if K-h.snap<1 and h.spos then
        x,A,M=h.spos,h.syaw,0.3;
    else
        x=if j.frozen()then
            x
        else
            nil;
        end;
    else
    end;
    if typeof(x)~="Vector3"then h.mode="none";
    h.live=nil;
    return;
end;
h.pos=x;
h.at=K;
h.hit=0;
h.vel=G;
h.err=M;
h.yaw=type(A)=="number"and A or 0;
h.mode="est";
end;
j.snap=function(h,K,S,i,x,A)h.snap=A;
h.spos=K;
h.svel=t(S);
h.syaw=type(i)=="number"and i or h.syaw;
h.dk=type(x)=="number"and x or 0;
if h.mode=="live"then return;
elseif  j.dead(h.plr)then
    return;
end;
h.pos=K;
h.vel=h.svel;
h.yaw=h.syaw;
h.at=A;
h.hit=A;
h.err=0.3;
h.mode="est";
h.void=false;
h.seen=nil;
end;
j.sync=function(h,K,S)local i=h.plr;
if j.dead(i)then
    h.mode="none";
    h.live=nil;
    return;
end;
local x=b(i);
if x~=h.gen then
    local b=h.gen==nil;
    h.gen=x;
    j.spawn(h,K,b);
end;
local b,A=j.shown(i);
if b then
    x=A.CFrame;
    h.pos=x.Position;
    h.vel=t(T(b,A));
    h.yaw=o(x);
    h.at=K;
    h.hit=K;
    h.err=0.5;
    h.mode="live";
    h.live=b;
    h.void=false;
    h.seen=nil;
    return;
end;
if h.mode=="live"then h.mode="est";
h.live=nil;
h.void=false;
h.seen=nil;
if h.spos then
    if K-h.snap<0.25 then
        h.pos=h.spos;
        h.vel=h.svel;
        h.yaw=h.syaw;
        h.at=h.snap;
        h.hit=h.snap;
        h.err=0.3;
    else
        h.at=K;
    end;
else
    h.at=K;
end;
end;
if S then
    if h.mode=="est"then h.at=K;
    h.vel=G;
end;
end;
end;
j.crouched=function(h,b)if b-h.snap<0.5 then
    return h.dk>=0.5;
end;
return h.plr:GetAttribute("IsCrouching")==true;
end;
j.guess=function(h,b)local K,S=h.pos,b-h.at;
if K then
    if S<=0 then
        return K,h.err;
    end;
else
    return K,h.err;
end;
local o=h.plr;
local t,G=if j.crouched(h,b)then
    p.run*p.duck
else
    if o:GetAttribute("IsWalking")==true then
        p.run*p.walk
    else
        if o:GetAttribute("IsSniperScoped")==true then
            p.run*p.scope
        else
            p.run,h.vel;
            local b,o,i=G.Magnitude,K+G*Y(S,0.3),S-0.3;
            if i<=0 then
                return o,h.err;
            end;
            return if b>0.5 then
                if t>0 then
                    o+G*(Y(b,t)/b*Y(i,1.5))
                else
                    o
                else
                    o,h.err+i*O(t,3);
                end;
                return j;
            end;
            D.l=function()local j,h=D.load("b"),D.load("a");
            local b=j.storage;
            local K=math.clamp;
            local S=Vector3.new;
            local o,t=Vector3.one,{"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"};
            local G=Instance.new("Folder");
            h.own(G);
            local i={};
            local Y=j.weak();
            local j={names=t,owners=Y};
            local function O(T)local x=T:FindFirstChild("HumanoidRootPart");
            if x then
                if not(x:IsA("BasePart"))then
                    return nil;
                end;
            else
                return nil;
            end;
            local p,A,M,a=x.CFrame:Inverse(),{},{},0;
            for B=1,#t,1 do
                local N=t[B];
                B=T:FindFirstChild(N);
                if B then
                    if B:IsA("BasePart")then
                        A[N]=p*B.CFrame;
                        M[N]=B.Size;
                        a+=1;
                    else
                    end;
                else
                end;
            end;
            if a<8 then
                return nil;
            end;
            return{off=A,size=M,root=x.Size};
        end;
        j.grab=O;
        local function T(x)local p={};
        for A,M in x.off,nil,nil do
            p[A]=M-S(0,1.35*K((M.Position.Y+3)/4.4,0,1),0);
        end;
        return{off=p,size=x.size,root=x.root};
    end;
    j.kit=function(K)if type(K)~="string"then return nil;
end;
local x=i[K];
if x~=nil then
    return x or nil;
end;
x=b:FindFirstChild("Assets");
x=x and(x:FindFirstChild("Characters"));
local b=x and(x:FindFirstChild(K));
x=b and O(b)or nil;
i[K]=x or false;
return x;
end;
j.learn=function(b,K,x,p)local A=x and"duck"or"stand";
if b.stance~=A then
    b.stance=A;
    b.since=p;
    return;
end;
if p-(b.since or 0)<0.35 then
    return;
elseif  p-(b.learnt or 0)<0.25 then
    return;
end;
x=O(K);
if x then
    b.learnt=p;
    b[A]=x;
end;
end;
j.pick=function(b,K)if K then
    if b.duck then
        return b.duck;
    end;
end;
local x=b.stand;
if x==nil then
    local p=b.plr.Character;
    x=p and p.Parent and p:GetAttribute("Dead")~=true and O(p)or false;
    b.stand=x;
else
end;
x=x or j.kit(j.look(b.plr));
if not(x)then
    return b.duck;
end;
if not(K)then
    return x;
end;
K=x.low;
if K then
else
    K=T(x);
    x.low=K;
end;
return K;
end;
local function b(K,O,T)local x=Instance.new("Part");
x.Name=K;
x.Size=O;
x.Anchored=true;
x.CanCollide=false;
x.CanQuery=false;
x.CanTouch=false;
x.CastShadow=false;
x.Massless=true;
x.Transparency=1;
x.Parent=T;
return x;
end;
j.look=function(K)return K:GetAttribute("PresentationCharacterName")or K:GetAttribute("CharacterName");
end;
j.ghost=function(K,O)local T,x=j.look(K.plr)or"?",K.ghost;
if x and x.key==T and x.model.Parent==G then
    if x.src~=O.size then
        x.src=O.size;
        for p,A in x.parts,nil,nil do
            local M=O.size[p];
            if M then
                if A.Size~=M then
                    A.Size=M;
                end;
            end;
        end;
    end;
    return x;
end;
if x then
    Y[x.model]=nil;
    pcall(x.model.Destroy,x.model);
end;
local p=Instance.new("Model");
p.Name=K.plr.Name;
local A,M=b("HumanoidRootPart",O.root or S(2,2,1),p),{};
for S=1,#t,1 do
    local a=t[S];
    M[a]=b(a,O.size[a]or o,p);
end;
p.PrimaryPart=A;
p:SetAttribute("CharacterType","PlayerCustomCharacter");
p:SetAttribute("Dead",false);
p.Parent=G;
x={model=p,root=A,parts=M,key=T,src=O.size};
K.ghost=x;
Y[p]=K.plr;
return x;
end;
j.place=function(b,K,S)b.root.CFrame=S;
local o=K.off;
for t,G in b.parts,nil,nil do
    K=o[t];
    if K then
        G.CFrame=S*K;
    end;
end;
end;
j.mirror=function(b,K)local S,o=b.model,K:GetAttribute("Health");
if b.hp~=o then
    b.hp=o;
    S:SetAttribute("Health",o);
end;
o=K:GetAttribute("MaxHealth");
if b.cap~=o then
    b.cap=o;
    S:SetAttribute("MaxHealth",o);
end;
end;
j.drop=function(b)local K=b.ghost;
b.ghost=nil;
if K then
    Y[K.model]=nil;
    pcall(K.model.Destroy,K.model);
end;
end;
h.teardown(function()table.clear(i);
end);
return j;
end;
D.m=function()local j,h=D.load("b"),D.load("a");
local b,K=D.load("j"),D.load("g");
local S=D.load("k");
local o=j.players;
local j=b.remotes;
local b,t=S.slots,{};
local function G(i)if type(i)~="table"then return;
end;
local Y=tonumber(i.Victim);
if not(Y)then
    return;
end;
i=Y>0 and o:GetPlayerByUserId(Y)or K.key(Y);
Y=i and b[i];
if Y then
    S.kill(Y);
end;
end;
local b=false;
t.start=function()if b then
    return;
end;
b=true;
h.spawn(function()local b=j and j.UI;
local j=type(b)=="table"and b.UIPlayerKilled or nil;
if type(j)~="table"then return;
elseif  type(j.Listen)~="function"then return;
end;
local b,K=pcall(j.Listen,function(j)pcall(G,j);
end);
if b then
    if type(K)=="function"then h.adopt(K);
end;
end;
end);
end;
return t;
end;
D.n=function()local j,h=D.load("b"),D.load("a");
local b,K=D.load("j"),D.load("g");
local S=D.load("i");
local o=D.load("k");
local t=j.lp;
local G=j.players;
local i=j.storage;
local j,Y,O=b.snap_codec,b.root_frame,os.clock;
local b=Vector3.new;
local T=type(j)=="table"and j.decode or nil;
local x=type(j)=="table"and j.applyDeltaToCanonicalBaseline or nil;
local j,p,A=type(Y)=="table"and Y.simulationToVisualRootPosition or nil,{};
local Y,M={};
local a={};
local B,N,I=-1,{},{tick=-1,at=0};
local function R(n)local E,d=n.Position,n.DuckAmount or 0;
if j then
    local n,w=pcall(j,E,d);
    if n then
        if typeof(w)=="Vector3"then return w;
    end;
end;
end;
return E-b(0,(d>=0.999 and 4.05 or 5.4)*0.5-3,0);
end;
local function j(b)if type(b)~="number"then return nil;
elseif  b<=0 then
    return nil;
end;
local n=N[b];
if n==nil or n.Parent~=G then
    n=G:GetPlayerByUserId(b)or false;
    N[b]=n;
else
end;
return n or nil;
end;
local function b(n,E)for d,w in n,nil,nil do
    d=j(w.UserId)or K.actor(w.ActorId);
    if d then
        if d~=t then
            if o.enemy(d)then
                o.snap(o.slot(d),R(w),w.Velocity,w.LookYaw,w.DuckAmount,E);
            end;
        end;
    end;
end;
end;
local function j(K,o)local t=K.Sequence;
if t==A then
    return;
end;
if t~=M then
    M,Y=t,{};
    table.clear(a);
end;
local R=K.ChunkIndex or 0;
if a[R]then
    return;
end;
a[R]=true;
R=K.Actors or{};
for n,E in R,nil,nil do
    n=Y;
    n[E.ActorId]=E;
end;
local n=K.ServerTick;
if type(n)=="number"then if n>=B then
    B=n;
    I.tick=n;
    I.at=o;
    b(R,o);
end;
end;
R,o=K.ChunkCount or 1,0;
for K in a,nil,nil do
    o+=1;
end;
if o>=R then
    p,A,Y,M=Y,t,{},nil;
    table.clear(a);
end;
end;
local function K(o,t)local R=o.ServerTick;
if type(R)~="number"then return;
elseif  R<=B then
    return;
end;
B=R;
I.tick=R;
I.at=t;
local B,n={},0;
if o.BaselineSequence==A then
    R={};
    for E,E in o.RemovedActorIds or{},nil,nil do
        R[E]=true;
    end;
    local E={};
    if x then
        local d=o.Deltas or{};
        for w,P in d,nil,nil do
            w=p;
            local d=w[P.ActorId];
            if d then
                if not(R[P.ActorId])then
                    local w,r=pcall(x,d,P);
                    if w then
                        if type(r)=="table"then E[P.ActorId]=r;
                    end;
                end;
            end;
        end;
    end;
end;
local x=p;
for d,w in x,nil,nil do
    if R[d]then
    else
        n+=1;
        B[n]=E[d]or w;
    end;
end;
else
end;
for x,x in o.Actors or{},nil,nil do
    n+=1;
    B[n]=x;
end;
b(B,t);
end;
local function b(o)if S.vis then
    if not(T)then
        return;
    end;
elseif  S.aim then
    if not(T)then
        return;
    end;
else
    return;
end;
local S,t=pcall(T,o);
if S then
    if type(t)~="table"then return;
end;
else
    return;
end;
S=O();
if t.Kind=="Baseline"then j(t,S);
elseif  t.Kind=="Delta"then K(t,S);
end;
end;
local j=false;
I.start=function()if j then
    return;
elseif  not(T)then
    return;
end;
j=true;
h.spawn(function()local j=i:WaitForChild("MovementV2Remotes",30);
local K=j and(j:WaitForChild("RemoteSnapshot",30));
if not(K)then
    return;
end;
h.connect(K.OnClientEvent,function(j)pcall(b,j);
end);
end);
end;
h.connect(G.PlayerRemoving,function(j)N[j.UserId]=nil;
end);
h.teardown(function()table.clear(p);
table.clear(Y);
table.clear(a);
table.clear(N);
A,M=nil,nil;
end);
return I;
end;
D.o=function()local j,h=D.load("b"),D.load("a");
local b=j.workspace;
local K=j.collection;
local S=j.lp;
local j=os.clock;
local o=string.lower;
local t,G,i,Y,O=string.sub,{barriers=true,pvscells=true,pvsvolumes=true,pvsstaticocclusion=true,pvsvisibilitygeometry=true},{"BreakableDoor","BreakableGlass","Ceiling Fan","Flag","Flower Pot","Garage","Market Window","Snowman","Television","TugBoat","Vent","VertigoCar","VertigoCrane","VertigoGenerator","Water"},{"BreakableDoor","BreakableGlass","Garage","Market Window","Vent"},{};
O[Enum.Material.Glass]=true;
O[Enum.Material.ForceField]=true;
local T={["Counter-Terrorists"]=true,Terrorists=true};
local x=Enum.AlphaMode.Transparency;
local p=RaycastParams.new();
p.FilterType=Enum.RaycastFilterType.Include;
p.IgnoreWater=true;
p.RespectCanCollide=false;
local A,M={ready=false};
local a=0;
local function B(N,I)return N:GetAttribute(I)==true or K:HasTag(N,I);
end;
local function N(I,R)for n=1,#R,1 do
    if K:HasTag(I,R[n])then
        return true;
    end;
end;
return false;
end;
local function K(I)return B(I,"PVSIgnore")or B(I,"PVSDynamic")or N(I,i);
end;
local function i(I)local R=o(I);
return G[R]==true or t(R,1,24)=="__pvsvisibilityobjstage_";
end;
local function o(t)if t.Anchored then
    if O[t.Material]then
        return false;
    elseif  t.Transparency>0.01 then
        return false;
    end;
else
    return false;
end;
local G=t:GetChildren();
for O=1,#G,1 do
    t=G[O];
    if t:IsA("SurfaceAppearance")then
        if t.AlphaMode==x then
            return false;
        end;
    end;
end;
return true;
end;
local function t(G)return G:GetAttribute("PVSNegativeAuthority")~=nil or G:GetAttribute("PVSVisibilityGeometryVersion")~=nil or G:GetAttribute("PVSVisibilityGeometryComplete")~=nil or G:GetAttribute("PVSVisibilityGeometryFingerprint")~=nil;
end;
local function G(O,x,I)if i(O.Name)then
    return 0;
end;
local R,n,E,d,w,P,r={O},{B(O,"PVSOccluder")},{K(O)},1,0,0,(j());
while d>0 do
    local L,Z,X=R[d],n[d],E[d];
    R[d]=nil;
    n[d]=nil;
    E[d]=nil;
    d-=1;
    if Z then
        if X then
        else
            if L:IsA("BasePart")then
                if o(L)then
                    O=w+1;
                    x[O]=L;
                    w=O;
                else
                end;
            else
            end;
        end;
    else
    end;
    local o=L:GetChildren();
    for O=1,#o,1 do
        L=o[O];
        if i(L.Name)then
        else
            d+=1;
            R[d]=L;
            n[d]=Z or B(L,"PVSOccluder");
            E[d]=X or K(L);
        end;
    end;
    P+=1;
    if P%64==0 then
        if j()-r>0.004 then
            task.wait();
            if not(I())then
                return nil;
            end;
            r=(j());
        else
        end;
    else
    end;
end;
return w;
end;
local function K(o,i,O)local x=o:FindFirstChild("Barriers")or o:FindFirstChild("Barriers",true);
if not(x)then
    return 0;
end;
o=x:GetDescendants();
o[#o+1]=x;
local B,I=0,(j());
for R=1,#o,1 do
    local n=o[R];
    if n:IsA("BasePart")and n.CanQuery and(n:IsA("Part")or n:IsA("WedgePart")or n:IsA("CornerWedgePart"))then
        local o,E=n,false;
        while o do
            local d=E;
            if o:GetAttribute("PVSIgnore")==true or N(o,Y)then
                E=true;
                break;
            end;
            if o==x then
                E=d;
                break;
            end;
            o=o.Parent;
        end;
        if E then
        else
            B+=1;
            i[B]=n;
        end;
    else
    end;
    if R%64==0 then
        if j()-I>0.004 then
            task.wait();
            if not(O())then
                return nil;
            end;
            I=(j());
        else
        end;
    else
    end;
end;
return B;
end;
local function j(o)a+=1;
local i=a;
M=o;
A.ready=false;
p.FilterDescendantsInstances={};
if not o then
    return;
end;
h.spawn(function()local function Y()local O=a==i and o.Parent~=nil;
return O;
end;
for i=1,5,1 do
    if not(Y())then
        return;
    end;
    local O,x={},t(o);
    local t=(x and G or K)(o,O,Y);
    if t then
        if not(Y())then
            return;
        end;
    else
        return;
    end;
    local K=x and tonumber(o:GetAttribute("PVSVisibilityExportExpectedParts"))or nil;
    if t>0 and((if K then
        t>=K*0.9
    else
        not K)or i==5)then
            x=b:FindFirstChildOfClass("Terrain");
            if x then
                O[t+1]=x;
            end;
            p.FilterDescendantsInstances=O;
            A.ready=true;
            return;
        end;
        task.wait(2);
    end;
end);
end;
local function K()local o=b:FindFirstChild("Map");
if o then
    if o:GetAttribute("MapName")~=nil then
        return o;
    end;
end;
return nil;
end;
A.sync=function()local o=K();
if o~=M then
    j(o);
end;
return A.ready;
end;
A.eye=function()if A.ready then
    if not(T[S:GetAttribute("Team")])then
        return nil;
    end;
else
    return nil;
end;
local j=S.Character;
if j then
    if j:GetAttribute("Dead")~=false then
        return nil;
    elseif  not(j:IsDescendantOf(b))then
        return nil;
    end;
else
    return nil;
end;
local K=j:FindFirstChild("CameraPart")or j:FindFirstChild("Head");
if K then
    if K:IsA("BasePart")then
        return K.Position;
    end;
end;
return nil;
end;
A.clear=function(j,K)return b:Raycast(j,K-j,p)==nil;
end;
h.teardown(function()a+=1;
M=nil;
A.ready=false;
p.FilterDescendantsInstances={};
end);
return A;
end;
D.p=function()local j,h,b=D.load("b"),D.load("a"),D.load("h");
local K,S=D.load("g"),D.load("i");
local o=D.load("k");
local t=D.load("l");
local G,i,Y=D.load("m"),D.load("n"),D.load("o");
local O,T=j.players,j.lp;
local j=os.clock;
local x=o.slots;
local p=t.owners;
local A=math.clamp;
local M=math.min;
local a=CFrame.new;
local B,N=CFrame.Angles,{cfg=S,state=o,snap=i,sight=Y};
local function I(R)local n=x[R];
if n then
    t.drop(n);
    o.drop(R);
end;
end;
local function R(n,E)return n.mode=="est"and not n.void and n.ghost~=nil and n.cur~=nil and E-n.at<=S.mem and n.cerr<=S.err;
end;
local function n(E,d,w,P,r)if P-E.peek<0.05 then
    return;
end;
E.peek=P;
local L=d.parts;
local d,Z=L.Head,L.UpperTorso;
if d and Y.clear(w,d.Position)or Z and Y.clear(w,Z.Position)then
    L=E.seen;
    if L then
        if P-L>=r then
            E.void=true;
        end;
    else
        E.seen=P;
    end;
else
    E.seen=nil;
end;
end;
N.step=function()if not(S.vis)then
    if not(S.aim)then
        return;
    end;
end;
local E,d,w,P,r,L=j(),o.frozen(),Y.sync()and Y.eye()or nil,S.peek+A(tonumber(T:GetAttribute("Ping"))or 100,0,500)/1000,b.all();
for b=1,L,1 do
    local Y=r[b];
    if o.enemy(Y)then
        b=o.slot(Y);
        o.sync(b,E,d);
        if b.mode=="live"then t.learn(b,b.live,o.crouched(b,E),E);
    elseif  b.mode=="est"then local T,d=o.guess(b,E);
    b.cur=T;
    b.cerr=d;
    if T then
        d=t.pick(b,o.crouched(b,E));
        if d then
            local r=t.ghost(b,d);
            t.place(r,d,a(T)*B(0,b.yaw,0));
            t.mirror(r,Y);
            if w then
                if R(b,E)then
                    n(b,r,w,E,P);
                end;
            end;
        end;
    end;
end;
elseif  x[Y]then
    I(Y);
end;
end;
end;
N.char=function(b)if S.vis then
    if not(o.who(b))then
        return nil;
    end;
else
    return nil;
end;
local Y=x[b];
if not(Y)then
    return nil;
end;
if Y.mode=="live"then return Y.live;
end;
if R(Y,j())then
    return Y.ghost.model;
end;
return false;
end;
N.armed=function(b,Y)if not(S.aim)then
    return false;
end;
local T=x[b];
return T~=nil and T.mode=="est"and not T.void and T.ghost~=nil and T.ghost.model==Y and j()-T.hit<=S.age;
end;
N.target=function(b)local Y=S.aim and x[b];
if Y then
    if Y.mode=="est"then if not(Y.void)then
        if Y.ghost then
            if j()-Y.hit<=S.age then
                return Y.ghost.model;
            end;
        end;
    end;
end;
end;
return b.Character;
end;
N.ghost=function(b)return b~=nil and p[b]~=nil;
end;
N.fade=function(b)local Y=o.who(b)and x[b];
if Y then
    if Y.mode~="est"then return 1;
end;
else
    return 1;
end;
b=j();
if b-Y.hit<0.25 then
    local o=Y.cerr;
    if o then
        if o<=1 then
            return 1;
        end;
    else
        return 1;
    end;
end;
return A(M(1-(Y.cerr or 0)/S.err,1-(b-Y.at)/(S.mem>0 and S.mem or 1))*0.85,0.2,0.85);
end;
N.info=function(b)local S=x[b];
if not(S)then
    return nil;
end;
return S.mode,S.cur or S.pos,S.cerr,j()-S.at,j()-S.snap,S.void;
end;
h.connect(O.PlayerRemoving,I);
K.on(nil,I);
h.teardown(function()for j,h in x,nil,nil do
    t.drop(h);
    x[j]=nil;
end;
end);
G.start();
i.start();
return N;
end;
D.q=function()local j=Color3.new(1,1,1);
local h={white=j};
h.black=Color3.new();
h.world={fog=false,fog_col=j,fog_start=0,fog_end=500,time=false,time_hour=12,bloom=false,bloom_power=100,bloom_size=24,bloom_limit=200,hands=false,hands_x=0,hands_y=0,hands_z=0,sky=false,sky_preset="jungle",aspect=false,aspect_scale=1,cam_fov=false,cam_fov_val=90,hat=false,fx=false,fx_type="snow",fx_col=j,fx_rate=250,ambient=false,ambient_col=j,exposure=false,exposure_val=0,fullbright=false,fb_col=j,fb_power=200,no_shadows=false,xhair=false,xhair_col=j,xhair_size=100,xhair_gap=6,force_xhair=false,pen=false,pen_yes=Color3.fromRGB(50,255,115),pen_no=Color3.fromRGB(255,65,75),pen_size=12,third=false,third_dist=10,cc=false,cc_tint=j,cc_sat=0,cc_bright=0,cc_contrast=0,body_chams=false,body_chams_col=j,body_chams_mat="forcefield",tool_chams=false,tool_chams_col=j,tool_chams_mat="forcefield",tool_chams_kinds=nil,hand_chams=false,hand_chams_col=j,hand_chams_mat="forcefield",tracers=false,tracers_col=j,tracers_width=0.05,tracers_life=1.2,impacts=false,impacts_col=j,impacts_life=3,bomb_esp=false,bomb_icon_col=j,bomb_timer_col=j,bomb_timer_grad=false,bomb_timer_grad_col=j,nade_path=false,nade_path_col=j,nade_radius_col=j,nade_path_width=2,nade_zones=false,smoke_zone_col=j,smoke_zone_icon=j,fire_zone_col=j,fire_zone_icon=j,nades_live=false,nade_icon_col=j,nade_dmg_col=j,esp_set=nil,view=nil,zonefill=nil};
h.misc={scope=false,flash=false,smoke=false,hands=false,bullets=false,auto_plant=false,auto_defuse=false,knife=false,knife_heavy=true,knife_range=3.5,zeus=false,zeus_range=12,auto_reload=false,auto_reload_min=1,auto_buy=false,buy_primary="AK-47",buy_secondary="USP-S",buy_zeus=false,buy_nades={},buy_dirty=true};
local b=Color3.fromRGB(133,220,255);
h.notify={master={hit=false,kill=false},log={hit=false,kill=false},fx={hit={on=false,col=b},kill={on=false,col=b}},screen={hit={on=false,col=b,power=100},kill={on=false,col=b,power=100}},marks={hit={on=false,col=j,size=18,fade=1},kill={on=false,col=j,size=18,fade=1}},sounds={hit={on=false,name="mc bow",vol=1},kill={on=false,name="skeet",vol=1}},list={"primordial","neverlose","sparkle","mc bow","skeet","break","rust","applepay","bubble","combobreak","killcard","xp","na naxuy","stony","hentai"}};
h.attach=function(j)h.world.esp_set=j.shSet;
h.world.view=j.ViewResolver;
end;
return h;
end;
D.r=function()return"iVBORw0KGgoAAAANSUhEUgAAAycAAAMnCAYAAAAkqS2pAAABN2lDQ1BBZG9iZSBSR0IgKDE5OTgpAAAokZWPv0rDUBSHvxtFxaFWCOLgcCdRUGzVwYxJW4ogWKtDkq1JQ5ViEm6uf/oQjm4dXNx9AidHwUHxCXwDxamDQ4QMBYvf9J3fORzOAaNi152GUYbzWKt205Gu58vZF2aYAoBOmKV2q3UAECdxxBjf7wiA10277jTG+38yH6ZKAyNguxtlIYgK0L/SqQYxBMygn2oQD4CpTto1EE9AqZf7G1AKcv8ASsr1fBBfgNlzPR+MOcAMcl8BTB1da4Bakg7UWe9Uy6plWdLuJkEkjweZjs4zuR+HiUoT1dFRF8jvA2AxH2w3HblWtay99X/+PRHX82Vun0cIQCw9F1lBeKEuf1UYO5PrYsdwGQ7vYXpUZLs3cLcBC7dFtlqF8hY8Dn8AwMZP/fNTP8gAAAAJcEhZcwAACxMAAAsTAQCanBgAAAXJaVRYdFhNTDpjb20uYWRvYmUueG1wAAAAAAA8P3hwYWNrZXQgYmVnaW49Iu+7vyIgaWQ9Ilc1TTBNcENlaGlIenJlU3pOVGN6a2M5ZCI/PiA8eDp4bXBtZXRhIHhtbG5zOng9ImFkb2JlOm5zOm1ldGEvIiB4OnhtcHRrPSJBZG9iZSBYTVAgQ29yZSA3LjEtYzAwMCA3OS5hODczMWI5LCAyMDIxLzA5LzA5LTAwOjM3OjM4ICAgICAgICAiPiA8cmRmOlJERiB4bWxuczpyZGY9Imh0dHA6Ly93d3cudzMub3JnLzE5OTkvMDIvMjItcmRmLXN5bnRheC1ucyMiPiA8cmRmOkRlc2NyaXB0aW9uIHJkZjphYm91dD0iIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtbG5zOmRjPSJodHRwOi8vcHVybC5vcmcvZGMvZWxlbWVudHMvMS4xLyIgeG1sbnM6cGhvdG9zaG9wPSJodHRwOi8vbnMuYWRvYmUuY29tL3Bob3Rvc2hvcC8xLjAvIiB4bWxuczp4bXBNTT0iaHR0cDovL25zLmFkb2JlLmNvbS94YXAvMS4wL21tLyIgeG1sbnM6c3RFdnQ9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9zVHlwZS9SZXNvdXJjZUV2ZW50IyIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgMjIuNSAoV2luZG93cykiIHhtcDpDcmVhdGVEYXRlPSIyMDI0LTExLTE3VDIxOjI5OjQ2KzAzOjAwIiB4bXA6TW9kaWZ5RGF0ZT0iMjAyNC0xMS0xN1QyMTozMDoxNSswMzowMCIgeG1wOk1ldGFkYXRhRGF0ZT0iMjAyNC0xMS0xN1QyMTozMDoxNSswMzowMCIgZGM6Zm9ybWF0PSJpbWFnZS9wbmciIHBob3Rvc2hvcDpDb2xvck1vZGU9IjMiIHhtcE1NOkluc3RhbmNlSUQ9InhtcC5paWQ6OTM0NWQ3YWUtNWQ0Zi1lYjQyLTgzZGMtNDViOWQ2Njc5Zjg4IiB4bXBNTTpEb2N1bWVudElEPSJhZG9iZTpkb2NpZDpwaG90b3Nob3A6NGI4NjYxZjYtYWE0NC1iYTQxLTk2NmEtNzYyYTFiYjZmYTc3IiB4bXBNTTpPcmlnaW5hbERvY3VtZW50SUQ9InhtcC5kaWQ6ZDdjZDdhOTAtYmIyYS1hMjQxLTkyNTctZGRiZTc2ZjA3ZmE2Ij4gPHhtcE1NOkhpc3Rvcnk+IDxyZGY6U2VxPiA8cmRmOmxpIHN0RXZ0OmFjdGlvbj0iY3JlYXRlZCIgc3RFdnQ6aW5zdGFuY2VJRD0ieG1wLmlpZDpkN2NkN2E5MC1iYjJhLWEyNDEtOTI1Ny1kZGJlNzZmMDdmYTYiIHN0RXZ0OndoZW49IjIwMjQtMTEtMTdUMjE6Mjk6NDYrMDM6MDAiIHN0RXZ0OnNvZnR3YXJlQWdlbnQ9IkFkb2JlIFBob3Rvc2hvcCAyMi41IChXaW5kb3dzKSIvPiA8cmRmOmxpIHN0RXZ0OmFjdGlvbj0ic2F2ZWQiIHN0RXZ0Omluc3RhbmNlSUQ9InhtcC5paWQ6OTM0NWQ3YWUtNWQ0Zi1lYjQyLTgzZGMtNDViOWQ2Njc5Zjg4IiBzdEV2dDp3aGVuPSIyMDI0LTExLTE3VDIxOjMwOjE1KzAzOjAwIiBzdEV2dDpzb2Z0d2FyZUFnZW50PSJBZG9iZSBQaG90b3Nob3AgMjIuNSAoV2luZG93cykiIHN0RXZ0OmNoYW5nZWQ9Ii8iLz4gPC9yZGY6U2VxPiA8L3htcE1NOkhpc3Rvcnk+IDwvcmRmOkRlc2NyaXB0aW9uPiA8L3JkZjpSREY+IDwveDp4bXBtZXRhPiA8P3hwYWNrZXQgZW5kPSJyIj8+MyQA2AAB6jRJREFUeJzsvUmSI8mVrX0UcPeI8Ogysi2msKRyQE6YQy6A3ATXQ7711CZqAxzyDSglJVUiFDbC/zGL2UeEA/gHbtdw9NpVNTXA0LmfT8QEcIOhccAaPXpukzabDYQQQgghhBDi1CxO/QGEEEIIIYQQApA4EUIIIYQQQpwJEidCCCGEEEKIs0DiRAghhBBCCHEWSJwIIYQQQgghzgKJEyGEEEIIIcRZIHEihBBCCCGEOAskToQQQgghhBBngcSJEEIIIYQQ4iyQOBFCCCGEEEKcBRInQgghhBBCiLNA4kQIIYQQQghxFkicCCGEEEIIIc4CiRMhhBBCCCHEWSBxIoQQQgghhDgLJE6EEEIIIYQQZ4HEiRBCCCGEEOIskDgRQgghhBBCnAUSJ0IIIYQQQoizQOJECCGEEEIIcRZInAghhBBCCCHOAokTIYQQQgghxFkgcSKEEEIIIYQ4CyROhBBCCCGEEGeBxIkQQgghhBDiLJA4EUIIIYQQQpwFEidCCCGEEEKIs0DiRAghhBBCCHEWSJwIIYQQQgghzgKJEyGEEEIIIcRZIHEihBBCCCGEOAskToQQQgghhBBngcSJEEIIIYQQ4iyQOBFCCCGEEEKcBRInQgghhBBCiLNA4kQIIYQQQghxFkicCCGEEEIIIc4CiRMhhBBCCCHEWSBxIoQQQgghhDgLJE6EEEIIIYQQZ4HEiRBCCCGEEOIskDgRQgghhBBCnAUSJ0IIIYQQQoizQOJECCGEEEIIcRZInAghhBBCCCHOAokTIYQQQgghxFkgcSKEEEIIIYQ4CyROhBBCCCGEEGeBxIkQQgghhBDiLJA4EUIIIYQQQpwFEidCCCGEEEKIs0DiRAghhBBCCHEWSJwIIYQQQgghzgKJEyGEEEIIIcRZIHEihBBCCCGEOAskToQQQgghhBBngcSJEEIIIYQQ4iyQOBFCCCGEEEKcBRInQgghhBBCiLNA4kQIIYQQQghxFkicCCGEEEIIIc4CiRMhhBBCCCHEWSBxIoQQQgghhDgLJE6EEEIIIYQQZ4HEiRBCCCGEEOIskDgRQgghhBBCnAUSJ0IIIYQQQoizQOJECCGEEEIIcRZInAghhBBCCCHOAokTIYQQQgghxFkgcSKEEEIIIYQ4CyROhBBCCCGEEGeBxIkQQgghhBDiLJA4EUIIIYQQQpwFEidCCCGEEEKIs0DiRAghhBBCCHEWSJwIIYQQQgghzgKJEyGEEEIIIcRZIHEihBBCCCGEOAskToQQQgghhBBngcSJEEIIIYQQ4iyQOBFCCCGEEEKcBRInQgghhBBCiLNA4kQIIYQQQghxFkicCCGEEEIIIc4CiRMhhBBCCCHEWXB16g/wkEkpnfojCCHOk4d6ctjs+fxL/l72/d+FEGfMZqND/FhInAghxLxc8gB7X/S/36NRjBBC7IjEiRBC7M9jHpSLIbY/SKQIIcRElHMihBC7kyBhIspo3xBCiInIORFCiOlo0ClakYsihBATkHMihBDTkDARu6D9RgghGpA4EUKINhTCJfZF+48QQowgcSKEEONoUCnmQvuSEEJUUM6JEOKhMkdp15MOJK2u/v/5P/+n6XP89re/zf7POXst1T7Lb3/7282p+jq19h44s75Th8pDUX6LEOLiSWoqczjO7GIoxEPnog84Phe3ipEWWLBMOSf97ne/2+sz/O53v9vn6bO/nhduwFmdow8pnnWRF2IGNF4+HhInB+SMLnxCPFQu7iArnXPnFCSiTiRUjAd83tbFXog90Hj5eEicHJAHfJET4tRc1MFVO89KlJyWRyZUdMEXYkc0Xj4eEicH5AFe2IQ4NRdzULWcWyVMzoeaSAEe3PlcF34hJqLx8vGQODkgD+xiJsQpuZiDSaLk8nkkboou/kJMQOPl4yFxckAe0EVMiFNxUQfRQxMmf/jDH/b6rF9++eVFX2BKIuUBndsv+vcR4phovHw8JE4OyAO6gAlxbC7q4HkoomRfMTIn5yZszrza1z6c1fcsxLmi8fLxkDg5IA/kwiXEMbmog+bSRck5iZG5OaS4OWQ/mROiwYAQFTRePh4SJwfkgVywhDgGF3WwbDabg4qOhywaTskx3ZiuL8ulX2Av/fMLMRsaLx8PiZMDInEixChHOUimnudO4XZcgiD5+9//Xv2Mn3zyycVdUM4tfOx3v/vdWX0e4lw/lxBHQePl4yFxckAkToSoctADZMq57ZShV+csSsbEyCE4tcA5J7FypkLlHD+TEAdH4+XjIXFyQCROhAg5C1Fy6lyQcxQlpxAjY0is3HOGQuXcPo8QB0Xj5eMhcXJAJE6EGHCwg0KiZDrnKEbGOKVYOQehcmYi5Zw+ixAHRePl4yFxckAkToTIOKkweUii5BxExTfffJN9hl/+8pf4/PPP+x/iP/7jP47+mSIOJWZOKVTOTKAAEiniEaDx8vGQODkgEidCAHjEomQuQXJKMeJFCPPLX/6y6TV+//vfVx9/+fLl0S9Ec4qWUwmVMxMp5/RZhJgdjZePh8TJAZE4EeIwwuScRckcguQUYqQmQjytosQzJlKYYwuWucTKKYTKGYmUc/kcQsyOxsvHQ+LkgEiciEfO7AfAuYmSY4Rq/frXv975NWuhVVPEiLGrKPG0ihT/fhw21squ4WVziJVjC5UzESnn8BmEmB2Nl4+HxMkBkTgRj5hZd/5ji5JjJa1/+eWXe73Pn//85/75YwN33vaxEH0nu4iVS3RVTixUNLAQDw6Nl4+HxMkBkTgRj5CjipLHJEiOKS6++uqrk5y83rx5c/AL0r6C5RJzVU4kVDS4EA8KjZePh8TJAZE4EY+MowmTuUSJBMk9pxIjLRxasHix8lCFym9/+9vNCa5JGmCIB4PGy8dD4uSASJyIR8RsO/tDECWWP7JLvsgxBMk5i5ExDilW9hEqwGWEfx3ZRdEAQzwYNF4+HhInB0TiRDwSLkaYHFKU+IT2qcJkiig5prj49ttvD/peL168mPUiNJd42bdnyzkLlSO7KBpkiAeBxsvHQ+LkgEiciEfAwYXJubslxxIlxxAkuwiRn/3sZ6Pb/Od//uek15xbsAD7iZbPP/98s09TyXOt/HVEF0UDDXHxaLx8PCRODojEiXjgXIQwOYQoicr+jomSXcK1Di1IpoqRFiHSwjmIFWC6YNlXpADnJ1SO6KJosCEuGo2Xj4fEyQGROBEPmIMKk3MUJVP7kOyTOzJFlBwy7IrFyC59UWpwk8WpYiViXwEzRajMIVKA/YXKXCLlt7/97QY4+DVLgw1x0Wi8fDwkTg6IxIl4oBxMmJyTKBnr0h6Jkn2T2VtFybfffpvGXIxdBvw/+9nPZhchrczdEf6jjz7KXu8Pf/hD83N3cVTGthkTM/sIlTlEigkU5gDXMA04xMWi8fLxkDg5IBIn4oEyy47N5559RckcgoTFyJS8kUOFa3355ZfZ3//v//2/g5xQTiVGWjmUaGkVK7vkqoyJlUMIlUMJFGPG65kGHeIi0Xj5eEicHBCJE/EAmVWY7CNKTilIgMNU19pHkBxaZHz33XeD1//pT3/a9Nw//elP2d/Pnz+f7cKzj3iZIlT2TagvPTa3UNlXpNQECjDLdU2DDnGRaLx8PCRODojEiXhgzCZMTu2UHKMPya6CBGgTJYcSI5EIMVrFyBjnKFY++uijzSHdFGPXDvVTRMqhBQqw9/VNAw9xcWi8fDwkTg6IxIl4QOw/XXpit+QYJX+nJLKbKDmlO1ITIsB8YmQML1aYuYTLFNEyRagYc4R/nZNIObBA0cBDXBwaLx8PiZMDInEiHgizCJNTuSXnJkr+5V/+ZdL/MVWQjAmOMbwg2ff1SoyJjppgmfI6Ea1CZReRYuyaVN9aBaxVpBxaoAA7Xes08BAXh8bLx0Pi5IBInIgHwMmFyaWLEiv1O6VHSKsg2VU4RI7IoURIK60iY0y0TBUrrULlr3/9684Xy6llioFH4aJo8CEuCo2Xj4fEyQGROBEXzn5B5ScK49pHlMyVT8K9R1pFSYsgmUOMHFKE/PDDD+FrP3v2bO8LTUl0zClWWoQKl2jepbdKq1A5N5FygER5DT7ERaHx8vGQODkgEifiwtk9oPzIwmSXju3MnKJkTjEClMVELR9kDgFSEhpzModoAdoEyJ/+9KdmoTI1qd4Ey1Sx0iJUWkXKMap6zSxQNPgQF4XGy8dD4uSASJyIC+Yihcmh+pPURMmXX345e3UtLy5KQmRfEbKvAPnss88mbf+3v/1tdJt9BUurAPnqq69Gt9u18td//ud/ThIqYyKFE+fPXaRIoIiHisbLx0Pi5IBInIgL5SKEyS7lgOcQJFz6d0yU7CpI5hYjNREyVWB8//33e53Ybm9vJ190WNRMFS8tYuX169eb//7v/256vV1clVahMkWkAGWhcowmjiWBInEiHioaLx8PiZMDInEiLpSddtxzFSZTO7hHomRKc8RdBMmcIVpjbkhJjOwrOvZlimjxDkyrYBkTKq9fv+4fbxUrwLRclRahMlWkALFQObSLMoNA0QBEXAwaLx8PiZMDInEiLpC9hAmwuzhpESatomSqIAGGomRqc8SpCe1zCJKWsCwWI6cWIFNpFSxRuNiYYKkJFRYpwHxCZUoy/ZR8FGMOgQJMEykSKOKxoPHy8ZA4OSASJ+ICOYlrckphcminZC5B0pofYmJkVyHy448/HvXE9fTp050uQjXhMsVZac1RmRL6BVy+SNlXoEiciIeGxsvHQ+LkgEiciAvjJK5JqzC5JFFybEHy8uXLSf/7oQXIxx9/DAD4//6//2+n5+8qWIChaDmEUJlS+QuIhQoLFGB/kXKofJRWkeIFinJPxEND4+XjIXFyQCROxIUxvVHBBQqTY4iSfRLaxwSJCYtPPvlk7KWy7VswUdH6WXbhH//4R3//yZMnzRegXQRLTajsE/ZlWI+VfYTK1L4pc4iUMxQoGoiIs0fj5eMhcXJAJE7EhTFtqtOdO6aKkzmEyTmJknMQJFMdkefPn5/8JMViBZgmWIxW4cJiZU6hwo0gd+2lcshQrzlclBaBIvdEPGQ0Xj4eEicHROJEXBB7CRNgmjg5pjDZV5QAsTD54osv8M9//jN83hyCZCxUa4oQefv2bQKADz/8sPUp4fPnpEWE/OMf/9hJrAB1wXJIR2WqUDmkSJlToOzinqhrvHhIaLx8PCRODojEibgg2uMvzkCYAOPiZN/qW8BQlHzxxRcAsLMoiQTJlGpaLYJkqhA5hPDYhylixIRES25LJFaipPpTCJWxnJSaSJmry3yLSJFAEY8ZjZePh8TJAZE4ERdE085aOl+0ipNTCJN9RYkJEmA3UeIFie8zsq8gaRUjU0XImzdv9n4N5n//93/7+zc3N80Xnl2ck++++674nJKjckihModImctFObZA2fE6qIGJODs0Xj4eEicHROJEXBCjO+slCJM5RQkwLkxKouSQgoQFQkmQTBUR7969Sx988MGUp+wNixWmRbhMFSyRWJkS9gXMI1QOLVJaXZR9BMrUEsN7XAc1OBFnhcbLx0Pi5IBInIgLYWdhArSJk1MLk7lFCRALExYlxxQkLWLk3bt32Tb7iJF9Q8EicbGPWBl7bePZs2ebKARs1/wUe83a54lESEuVLwkUABIo4ozQePl4SJwcEIkTcSFUd9RzFyb7uCWlRHdgHlFyKEFyCDFyLrknJi5KYgWYJyysFPp1qER6IBcj5+Ci/PGPfwy3mVOcAMDvfve7fQYaGqSIs0Dj5eMhcXJAJE7EBbCzMAHGxckphckxRAmwFSatoqQmSGqlfcfEw5gY2VV8vH79eqfP4/n666/7+3O6Icb//u//jr5u9DolNwVoFyr7uCktIuXSBcqe7gkggSLOAI2Xj4fEyQGROBFnzkHDuY4VyjXFLSn1KtmlLPAUUVISJNb0sFRWuCYA5hQj/FqvXr1qfdpesFjxzJF3UhMrpefuIlR2DfvyQmSfUK99BEotxKsmUKa6JxIo4tLRePl4SJwcEIkTccY8SGGySxPFN2/e7C1KgFiYRKLkUIJkqrNi7CpGSq/XihcONbESbe8ZEyvff//9LEJlVzfFXtOvmypSIoECAH/96193ruZVquQ1pzgBFN4lLhuNl4+HxMkBkTgRZ8pJhcnf//73BADHEia1zu6RMDmEKBkTJEBZXOwqSPzzSiJkX5FxCL755htcX19XL077iJVIqBwykX4sN6WUND/VRfnoo482f/jDH0pPOblAkXsiLhmNl4+HxMkBkTgRZ8rO4uShCJMpbsm+omRfQdIarjUWmrWPCOHX2+V1vvnmm3D9mADx1ATJjz/+WHysJDyePHmy+eqrr5q3LzV9PJVIKQkUux8JlTkFyi7uiQSKuFQ0Xj4eEicHROJEnCGPQpiURMl3332XfvrTn4br/bpDiZIxtyOqqrWLIGkREe/fvx9s8/Lly7Gn7U1JrHh2dU+ePHmy+ec//xk+pyQ8Dh32FYmUVoECAF999dWkMK9dRIqJEyAXKHOHd6m8sLhENF4+HhInB0TiRJwZTTtkdE6YQ5jM0fV9bmGyb7J7qyipCZLb29tJIqYkSGpiZBcRcsxwr7dv3zZfiEqCZS6hMjWRvuSmALFQ2UeklFyUFoECDEXKHAJlV3EC7HWN1MBFHB2Nl4+HxMkBkTgRZ8ZOrsmphYmVC95VmJgAaREmxxIlJUFSes5UQWJipCZAzjHXxPPtt99W3ZOpQgUoh3954WF9VqLXmuKmjAkU4F6ktFb1AmIXpSRQgLqL0ipQDuGeABIo4nLQePl4SJwcEIkTcUbs5Jrs22RxTJi0uCXAfsJkiigBtsJkblEyVZAAsSiZKkimiJDIYTFevHjR+jIDvv3226btWnNQIqflUEJlV5EC5G7K3C7KPgIF2IqUMXECHEagmDgBdr5WavAijorGy8dD4uSASJyIM+Ig4mQf16TFLQF2EyZzh3AdQpTMKUiArSgZEyMlAVISHzXBMgUWD61ipfR8xouGsUpfkcj4+uuvR8UHd6xvFSotIqXUJ8WLlDkEChC7KK0CZe7GjPy3BIo4dzRePh4SJwdE4kScEZNDug4dzjVX13cvTFrLA+/ilrSKkjdv3oTiY448kimChLc9tPiYk++++w5XV1fVi1MkQCLRcHNzsyn1UCn1WmkVKlNFCrAVKi0ipcVFef369ea///u//WaTw7wkUISoo/Hy8ZA4OSASJ+JMmOyanCKci0UJkAuTllLBUZf3OUWJfy6wnyjZVZAA96KkZTsvSFqFyDEFS2soV02wtAoVoBzKxdu3ihSgnEDfIlJaQr0eskCROBGXhMbLx0Pi5IBInIgzYXZxMiZMgHLJ4HMQJq0hXC2i5M2bN4N10d/AVni0lv31LskUQVITGFPFx93dXbb97e1t83Ovr68333333ZS3C1/DryuJlVahUgr/2lWkAO3NHX241y4uSqtAAaaVG/YCxYsTQAJFPE40Xj4eEicHROJEnAmTQrpOkWdSCuUaC+P64osvAGBUmEytwlXr6G6iY4ooefr0adU5YVrCtiJB0ipGnj9/PrrNqfj+++9Hw7mAWID4daVKX1GOSuk1bVsOC2sRKlFzR7/NmIuyi0AB9u+H0uKeAPMJFC9OgJ2unRrIiIOj8fLxkDg5IBIn4kw4mjiZS5i0uiVAmzAZa6ToRYk9j7cZEyV+3evXrwfb7JvY7gXEkydPRl8P2AqSKQLEuyVz0yJCgHvBUtt+LqFyKJECACxUSiKlxUXZV6AA9a7yU8K7gMMJFLkn4hzRePl4SJwcEIkTcQYcVZgAcTjXnMLERAkwLkxevXqV/V1yS6aIEl7n/379+nX4eE1ojJX+bXFJItHx/PnzUTHSKkD2ESqtIqT1uTWx0iJUSg0fTWxw93r/3LlEyr4uytdffz2ah1Jq2Aicn0CReyIuAY2Xj4fEyQGROBFnwMnFydQGi7VQrjmFyZwhXK2i5P379ylqjDjmkpTCtvy6m5ub8LuOxIXPGzl1WNcPP/wAYFzM1EQJ57Z4YTHVTamJFN5uSl6KD/ea4qIcWqDsmiAPHEagyD0R54bGy8dD4uSASJyIE3NyYQKMuyYtwoRFCVAXJp9//jm+/fbb/u853JJSCFerKGnNOYlK/7a4JF6UlJyO29vbJhFy6JAuYFyEmFipbd8iVMbcFOu5UhIg+4qUXV2UXcO8gFyk/OlPfxqsM44pUI4kTgAJFHEgNF4+HhInB0TiRJyYo4gTEyZAu2tyCGHy+eefA0BVmMwVwmWixD/uywN7AVLLOeGyv7u6JF5U3N3dpWfPnkVv2SxAVqvVLCey5XI5+WLD4oPFyiGEyhSREm23i0hpdVEkUCahQY04CBovHw+JkwMicSJOyNFdEyAXJ5coTObIK2kVJVEye80lKeWQtAiSmhB59uzZJKdkTKzsIkJ+/PHHpueXBIjloZS2YyFREipepETb7JKXUhMp+7goXqDw9sYpBMof/vCHncO75J6Ic0bj5eMhcXJAJE7EiZgkTID5Q7qOJUxMlAB1YfLixYv+731DuPw2vncJCxEvSloECa8rVdmKxIQXJdE2JiyePn3qH8oePyaRGGGxUtpuX6Ey5qbURAowHvJVEylTXJTWMK99BEpLgjxwnCaNLFD2vIZqcCNmRePl4yFxckAkTsSJOEvXJBImwFCczClMjuGWRKKE/26trnVMQdIiQg6VdzKlehcLkpq70iJUStuMJdHPKVLGXJSxMK9TC5RInADTBUpreJfEiTgnNF4+HhInB0TiRJyAs3RNvvrqq+RFCXBYYcJuCZALk6mixG/T4pa0iJL3798n3xSxJkpKCe1eSHhBUhIjd3d3qeSieHZ1VcbCvCKXpCRgotd6//793kJlzE1pDfkqiRTfdb7VRakJFCAO82oRKEBcyeuYJYblnohLQ+Pl4yFxckAkTsSROYkwAbbipBTO9fnnnw/W7yJMXr9+nf19DGHS6pbwfS9MxpLZjyVI7DlekJwinMtjwiMSK8BQUOwiVEwwjAmVfUK+WKSUXBQA+PHHH3dyUVryUOYUKLuGdwHzCJQZrqMa5IhZ0Hj5eCxO/QGEEJdNqSO8wY0WjSjP5BDC5IcffkgsTG5vbxPnlrDwsL9fv37dd3f3bsmYMHnx4gWePHmSTEy8f/8+cbjWzc1NYmHCjwP34uHu7i7d3t7i9vYW19fX4eMmMlarVVqtVun6+jo9ffoU19fXydb551xdXaWnT5/i6dOn/fP8tv49+Ln7LNFrwsH/Cy/2mfl1eHv+/PYcC3Xz72ff9/X1dbI+L/7zvH//Pt3c3CQrQOB/o/fv3yfOHfKPv3v3Lj158iS9fPkyfMzuP336NHGJab8vvnnzJsyDsn3awhWtXw+wPQ4+++yzflv+jn0voAjrKWTYscrOZ3RMRxMTv/71r7NJjF3QgFCIx4eckwMi50QckbN0TaJwrkiYfPTRR9m6XYTJp59+mokUPzC7vb0NB4L8d+SW7BvC5atslVwSGyyP5ZpcX1+HA/voObu4KLXX3ZfW5HegPbTr7u6u6qhcXV1txnqm1MK+xkK+fMf5KJzrm2++qbooT5482fzzn//s7/N2rWFeuzoohw7v6p4z2T1RaJc4NzRePh4SJwdE4kQckUniZB9hAgxzTS5VmMxRHrgWwuVdEn6+OSS1x+1+VO53qiDh509NjvdEzseURPcay+Vy05qHMrdQ8WFf/rFa8vwuIqUkUOxvfz8SKccSKPuEd3XPk0ARF43Gy8dDYV1CiEnUusHXOIUwub29TbsIEw7h8sLEHquFcHH4lg/tscfYKbHHOQzp2bNnfZhSKZTJh2z5sK7ocd7Gb9caymWhVrzMFeJVCu3yz4++D36f0vdVCv3i38LCvvxjtd/1yZMng3Av3mcA4OXLl+BQLt6v3r59m54+fZqi/bFW7nqOEK+f/vSng5CvOcO7AOwd3iWEeDzIOTkgck7EkTh71+QQwuTTTz/t79t6L0z4+SVh0uqWtCS810K4xlwUoN0hqTkfU0K6eLvosUPCrsQ+oV0//vjjaLL8VEfFOyaRkwIA7969G7guBjspJbeEk+L3DfM6hIMyZ3lhoJ4gL/dEnDsaLx8PiZMDInEijkSzOJlbmABDcdISzuUrc80tTLgiV5RfUsstAcrCZJcQrl1EydyCJMovaREhc+Wc7NI1/urqqim8a6pQ8a9bEyr7ihSu7LWLQAGASKQcUqB89dVXJwnvkjgR547Gy8dD4uSASJyII9C0k80hTnbtaTJVmIz1MTm0MCmF3ZRCdnYVJRxWZOt9la0xQTJFsNQaNNL/6DcpbltjTIy8fft2p+eaKDBxMYdjUhIqU0UKCxTbju97kcJC5ObmZhN1kgfKLsqlChS5J+JS0Xj5eCjnRIgHzlyuCdBWNvgchQmXCfaPHVOYWM6DOSU+dwLY5k34kr/2/LHHOceklqNxdXWVnjx5kuVp+BLDpXLDY9Rex97bL/YetfeP/j/7H/1z+bus5aBEj9d+K8tJ4c9jv3npd3///n168eJF5rxZ7pLdt32P1wNlQV3a13fNQWHevHlT/b2jMM1jlRfWAFGIh4+ckwMi50QcmNlck5ZwLi9MonAuIE+Y5UGMJdiaONml83st+b0mTIDd8ktsUGn37fFdRMmYU2IDZL++JWSrFq5l25srEgmNXcK3vMtSc0PGGHNaWhwQu79vDgq7KS1OCjd+LDkp5pawm8I5KS0uyhQHpaVRI3DvorCDwu7J69evN//93//df0el/BN2T4B2B0XhXeLS0Hj5eMg5EeIBM8fJNBImJfYRJvz3oYUJz04/ffo0m8HeRZjc3d2FVZy4MlTkYPDsP6+316xV4WIHpdSckd0Rfr53JbyD0rK0uCEtrxF9npoDEr0///++cph/ff96te89clLsvn3X9hvbet5Pnj9/nu0nvG9wda+ai8L7MjcIjfZ9f2yYg8LwMWQuisHH4T//+c/M5fTVu4D7Y9znl7U6KHJPhBAl5JwcEDkn4oAcxTUpCZMx1yQK5wLuxUlJmJhrcgxhAtSrcUXC5P3794PBJrAVK7yOGyVGTokJCr8eaHdQIoeE3QzvhhzKQdmVmltiLky0jV9nf0fP8Q7Kro5JtD5yTEouivVI8Xko9P82uyicKB85KD7/BLh3UNg9AXIH5euvvw7dE+CwDkop/0TuiThHNF4+HnJOhLg8JgmTXZnimNS4JGHy/v379OTJk2S5ATVh4t0SWxfNrlvvDs4DsfV+Nt+vH8shsec9efIkdCBKjgO/D69bLpfpkEuLWxLlw5RckJJLxL+BfV+7OibR9pFjUnJRbP+5ubkJ++J4F4X3y1evXmX7aC1M8c2bN4P8E+DeQeH8E8+rV6/6x7yLuauDcmg0UBTi4SLn5IDIOREH4uCuSU2YTHFNeCDjxQkPgj7//PNQmADAixcvsvezAdeuwmRq0rsNLH0Oye3tbeiW8KB0HweFc0mibSIHZMwd4b9vbm6KTsl6vT7IyWuxWFQvOO/evQPQ5pjYupLLwn97x4RdjdJrlBwTfi1bHzkmUVUvdktK5YcjF6XVQeFO8i0OCrsnL1682Pz5z3/uv6M5HBS5J+IhofHy8ZBzIsRlMZtrUgvnahUmnqiKjzGnMAHibtmRMPH5JbZtJEy8W2J5A94tYWHi3RJg65TYul0cFM4lsW2iHJJafgkvy+Uy3dzcwDsY6/U6+QWY30EpvRcvV1dX2Wfkzxq5PN4ZKrlC3jEpfa8tjol3XoDYMfGd5v3+VXNRLKSQ81BaHBTuJN/ioPCx9u2332YFKXZxUIDdOshPyT/hyZY9B4uaPRTiTJE4EeJymHwxHSsfHFEaKJR6mgD5gMTgwUutNOkuwsR3fwfKwgS4D+OKhAmH0/g8kiiMy0QJr/PJ7iY+oqTpSHD4hHR73bu7u8HgOhqk1wSJFyOr1apZiNh3UQu/al1K7+E/GxALGC9YzPWpCZUo4R7YiosnT540iZRSGFgp1CsqPWwChdcBgIV62XfNYsWHeV2CQLHJiSkhXqWJkJbS5kKIh4nEiRAPjH1ck9YEeGA4K1pzTRge8HCsOw+SrJ+JURImfkBWEiZRfkkUxmVuid3nWe7ILeHO7t4tidbVXBDOjyjlUERiZkyQ7OpMRK83dbm5uQF/7tIyJly8WPHPiYRKJPoiMbOrSCmti5y0qS6K7ZenEigg9hUock+EEFNRzskBUc6JmJHmnWnXXJMpwgRozzVh14QHOj/88EPiUqYl18QGVB999NEgGZ7vjwkTu+VGeC0lgm9vbwfrWJQA9wNTnz8S5aBElbjGHrdbGyz7x7vPnv3NOSNRbon/255zfX3tVw+2qW5AjOWXGO/fv69u73NJVqtV9rd/3nK53ES5K2N5I3695YmMbWvrohyVq6A3iuWXfP/99825KJaHcswcFK7gBdRzUEod5IFtF/mx/JMT5p4Ayj8RDWi8fDzknAhx/kwWJjWmhEuMCROjJExqzCVMnj59mqLKRbsIk5Jbwn1LIreEhUnkoESz9zZbX3NBfNgWP7/mkEThXC1uSC0fZLlcpuvr61EX5fr6GtfX16P5Jfy6pcVckprL4kPUbBv7H2uhXbX13I1+LKzLti+5KLzP2P5Uc1Fsv+Q8FN6Pj+GgsKsJ1B2UknsylRO5J0KIM0PiRIgHAl+gp+aatHSAN1iYfPnll9WBSM01sfv7ChP/njZwaxEmNzc3g3LAt7e3g94lpaT3KLfEr4sGtsvlMswVse1Kye21cKeaIPFiJAqVArb5HjXhwt81f26jRXT41+Xn8eLFEL9nlMtydXWVhX7Vwr84R8W/phcpfl3p+bZdVI64lItyc3MzyEWJwrxKAoX39WMLFGDbWHXf8C7lngghDIkTIc6bWS/MpXAuv65VmHh4gMIDmVI4Fw+EeIA0Jkw++OCDTJhwONcUYWLP53V+oBglOU9xS6KBtB8k8/a1PBLbtkWQjImRSEAsFou0WCya80Nubm4wNYfFL4vFoiqGap83Enb2uUyo2Proe4zcqeg3iXql2PNtnQkS2weida0uCnCfLN8iUACcTKBYBT7OQYmoCRTm17/+tXJPhBASJ0I8BPZxTYDyrCUTCZNaONdPf/rTwWuUHJMff/wxffzxx4NtSsKEB1IlYWLUhAkPDqN1YwnuwNAtsRl12x4YihJ7LArpssdK4uLq6qooArzLUHMhrq+vwyaMY85Hi+BodU1KoVvd9wy/3ViVsehz2Pfb4qaUfo+SSOGkeRMk3jEpuSjX19dhRS/eB+cQKP44mUOgMFwivBbeVargNVaeHGh3TxTeJcTDQOJEiEfCPq7JmDDxlMK5gPtckxZhElXlKgmTp0+f9jH4xrt379KYMOneZzBrfX19nZULtnVehERuiR+wcjiS3ZbCiXjgXBILUwTJmAioiZBdckVa80xack6miBX+7kruSIubEgkSv46re0VCtNVF8YUVSmFeJYHy4sWLJoESOYz7CpRdwruMQ7onQoiHgcSJEOfL5NnCKRdqGwCwa7KrMNmlOhcQh3IB04WJrePBWosw8QNB75bwLLetA9rdEhYqXpT4bSNRwi6Jbc8D6jFB0uJo7JKo3hp21eqcjL3WlMT4MXek5KZEIXLAUKTwbz3molxfXw9cFL+uJcwrEijv378/ikBhSj1QpoZ3efx5J3Jyj+CeSOQIcSZInAhxwbQKkzmSSluESWlwUsozAe4HQ7USwXb/EMLE/rYBYeSWcP8RW8fblNwSP5jlUsB+AO3DqkyUlAbjHOZVEyTRIH9MCLTknbx//36B++vHYHn//v1gqb1WS86Jf4y/w9r/GX3P/Fx2U/g3KIkU/p19qFf0O3NYl/0drWsJ8+KGjS0CpXastAgUo9akMeKLL74YDe8ac0+A3St3CSEuH4kTIc6Tg15sp7omrcKE4895ZrWUAM+DIOB+0PTmzZv+vq2PBlaRMLm5uZksTIBhGFfJLWGxMuaWAMMBrR8s83NtsOsFBocdzSFIakLk/fv3i0gMpJQWvEx1XKLn8xIJmNb/oeX/t++5xU2piZRSGJeFetn6SKBELkpLmFdUyYv/LgmUsWOmJFAMrpxXEiiRe9KKFygt7kkrck+EuGzUhPGAqAmj2IPRnWcf18SLkxZhApTFSU2YRF3gx/JMdhUmAHYSJsBWhPAAseaWAHk/C++M+L+5Wzrf+teKtrUBtvUP4cfscWugaI/75/nn1J7n/766uio2YCytB+LGiovFYnN3dxduw/ffv3+f/b2kBoirSiNGfsyes1gsNlGzx2XXsHEZNGv0TRaXQXNHv439bc0Vl8vl5u3bt4NGjfw3APh1P/zwQ9agMWrYaM0a7e/r6+vNt99+mzVq7F47a8jI63j9999/P2jSCADffvvtoEnjixcvNgDw5z//OWzOCAD//d//Pdqc0Tdm5KaMtF22rtSUEZitMaMGRSJE4+XjIedEiPNjkjDZlZaZyV2ECRMJE2AbNhKFc5XCunz3d74/lzDxYVzmlvA2U9wSe9y6tPsZ+KiPCW/rnYJS+FHJXfDOCL8WOyB3d3cL2xZBqNZms1ma67HZbJYti9+Wnx+9x2KxSHd3d4u7u7uBe+NzTlpCwPz32OKm2Lra78O/vf+tp7go9ncpzGsuB8XnnwBxfyDO8+Ljkh0U49tvv03AfQ5KlBwPjId3AePuCQD85je/iV5+FLknQlwuEidCXBj+orura2KUXJNWYeKxwQrHppcaLRoczsXrrBSqLxds94F4kBbF57cIk9LfHMZlA9VSbokfzJbChwAUBYwfTNu2LeFOLEh4fU2MmDDw4VcmJtbr9XK9Xi/v7u6u7H5K6SqldLW8f/ErXnjdarW68s9lsWLL3d1dL1L4M/nPH4WBlfJNfBgXcO/0jOWm8PftRUoU6hW5Zl6g+CT6sTCvuQRKlCAPbAUKrysJlE8//RTAMLwLGAqUqeFdU6nlzyn3RIiHgcSJEOfFUS6uNdekJVkV2AqTUjiXDV6YqAN8lGfSKkzs1guTMQdlijABhjPkPoyr5pbw376MrR/ollySMZegJEj8c8bEyHq9XgJYeAGy2WyWq9WqFx8Art+/f98vq9XqKrr//v37a9vehEonTK5SSr1YgXNnlstlL6Ds87bmnIwJFf9dW4nimkix35j/9oLSixjLHzJhy+K15JjMJVD8MVISKB988AH8OhYoBosSX9Aigqt3Te0c7ydL/u///b9J7okQjwuJEyEuiDlck7EkeGA8nCsSJkzkmtjsK5DPykYJ8K3CxCe/zyVMpia9j7kltdn8aEBt7xMlw3O/Dw7xahUk7EKgC6lar9fLxWKx9CLE7m82m2tb1uv1zWq1ukkp3aSUbgA8AfBksVjcLBaL/m97fLVa3fDzN5vNNb/2arW6Wq1WV8vlsndoOmFUFCo1sVIL5Yq+f/+9lqp8lUK9WIS2uig1QTKHQLFGjUxUwevHH39MkUD56KOPBsfpnOFdu8ACRe6JEA8biRMhzofqRfUYyXit4VwRHM7lXZNPP/00nHGtJcDzumMIk9Vq1VfjAvKB5FgYF1B3S0rhQCY+gG1ieesg2w+0vasC5zjwQB/kjnBeiBcjJi7u7u6eAHiyWq2eoBMfq9XqyWazeQrgyXq9fsoLgCebzeap3x7Ak7u7uyer1SoTLSZSlstl/1nYxfFChf+/klAp5dpE+SY1kWK/iT0HuBek7Jr43+wcBMpYBS8j6mnyww8/pEigzBXetYt7ArTnn7BAURKzEJeHxIkQ58Hk2b65XZM5wrm8MIkEiQ12ovCRaPBk68b6mOwiTNghsaaKQDyAHAvjqrklfnY9ckTGQrzsudwXxOec2GDdBuzmknQhW71TUhMkq9XqpnNHnpgowVZsPFutVs/W6/UzAM9Wq9Wzu7u72/V6/Wy1Wt2uVqvb9Xr97O7u7na1Wj0D8Kx77NlqtXpmYgad07Jarew2Eyrr9Xq5XC6Xq9XqCpQ0750fL8RKQqX0nUbC0YuUkgBZr9fh7+pdFt6fWOT4PBSfKL+PQLF1NYEyNiHAosT4/vvvUyRQDN8DpRbetS9jvZtmcFDkwAhxIiROhLgAzqU6Vy2cyw9MOJzL7tuAx2ZlgXqVrlZhsmtVLuB+oFgSJiZefC6BFyKtbkk0CC5tw2WDbeDtBQmLER6Y22uYS4LOgdhsNksLn6L8kSsTJBamtdlsMkGSUnp2d3d3C+B2s9ncrtfr55vN5vl6vX6+Xq+fA3iRUnqeUnoO4IWtt202m80tgNu7u7vblFIvVtA5Kfbe6/X6hkTS1WKxWK66PBWu8sU5M6XvhNd7N6WUb1L6fbyLYiJkvR42zPSCJdpfTBADCBPl7e8WgeL3de8gtgqU1vCuSJTwhEQpvAvIndc53JMjdI0XQpwAiRMhzpzowjrVNfnyyy+rF/6WcK5S9/daEnwUzvXRRx9lyfC2Psoz8bfHECactAzkidC1EsEtbklNlNhAGbgP8eKBtncD/HrvKLAoAWCD+OV6ve6dEnSixHJDNpvNk/V6/XSz2Txdr9fPNpvNbbc8X6/Xz1NKJkZeAHixWq1eAHgJ4OV6vX6xWq1erlarl93jLwG87LZ5sV6vX/BrbDab5/b6KaVnKaVn3Xv3YmWz2Vzf3d1dc/K8iZR3794tLQfF/nfviLx//77opvjiASWRYr+Fd1G8KGUXxT/fuyQc5sWC1++j9veYQOF93tZFAsXjj7co/2TO8K7o/OHPM63sEt61I3JPhDgBEidCnJ6DXgB3rXRTYt9wrihcxM/kcgK8wQOsuYVJaZBYckyi3JFWt4RFCIuSaPa/NvMf5aL4PiVchcuqZHFiu4VvbTabXpTc3d0N3BEWHZvNxpZXdn+9Xr8C8ArAq/V6/SraBiRivKtioWH2OUBJ9ZvN5hrAFYuU6+vrsF/KmnJr+DstuSklkWK/jX8d/i2BPD8oCvPi/cD2J3vM56F4UTwmUOxx29dvb2+LIY58bHDVrppA8ccts2t4FxDnrU11T5jW8C65J0JcDhInQlwYU1yT3/zmN+EFnfEDgmOHc0V5JmO9TKJ1+wgTH//Pg0UgH1T6pPerq6vQLfHhPz6hvRam1ZIz4Qff6FyExWLBeSaZU8LCBF3YFrrcEXIynpvjYcLDhMZ6vbblNe6FyGsArwG87oTIK/t7vV6/3mw2r9frtS2vWKx0r/1itVq9SCk932w2t6vV6hZdnool1JuIYpGy7pLl7f+07wyuCECUX9IiUvh3MpEB5EULvDj1YV68v/D2LXkoJYFSKuhg61igeDeF10UCxTCBEpUX9uFdXIEPGA/vqrkn7Ny2oPAuIR4uEidCnDFTSgd7So5JVD64NDAYC+cyYbJrOBfP0pbyTEpNFnndvsKEZ6Wjrt+RY8KJ6pFbwoLC8keiELAWUVISJCZK+G9zFNZdUvlisegdExYl6/uqWs86QXBrIVvmkKxWq97xQOeKpJReAXidUuqFiYkPkCixv0msvOr+fg0gEynoHJXufZ8DMIHyNKVk1cB6gbLqSg97kQISJiiIlJo4jHJSxlyUUiiXPc6uCb8W71P+MdvnWnvwXF9fJ9vvfbhXrYKdFygsRvwxaccvMHRS/LHeUr2rlBz/5Zdf7uSeAActL7zPc4UQOyBxIsRpme3CxxdnEyb7uiZMS7PFKeFcH3zwQV/GdKowqTkoNWFyfX09KkyAvDt4NID0YVytbokP4WoVJZGQsZK6JlDMRQBV41rdJ5Nfr+5L91qS+5P1ev101VXX6hyLFyZGbGEBwg6I3UcnRBCIEn6sEyK9s9IJlNfr9fp1Sil0UijsK6vytV6vb5bL5TWA6xUlyq+7csOr1aoqUlocLBMpQN47hn8TFpuRiOEwL/9c247LVPvHgGkCpeaY7CJQxvJPjKnNGYGtexIlxwNtDsrYea2G3BMhzh+JEyEuhNbZv1qOSanpYsShw7n2FSZWrYi3GRMm9pgXJhaeBWxntkulgqMwrshV4QGsHwBfX19jiijhilwlUdKtX242m4FbYo7J+r4PyTN0Vbdw71S8MAeD8kRebTabV514sHwSEx69C8KPp5TMWeHnZs8BhX/Zc2kxJ8WS6K0SWO+kbDabp3d3d08Wi0VfdtiaR7KL4kVKraKZ/42Ae1ESbX99fT0QnrbP8O8XFT+ItvP9UEoC5e7uLrGw9vuzHQssPlp7APnO8WP5J+yA2nFfCu+akhzPfP7551X3xPDnulb3RAJFiPNG4kSIM4UvoGPCJLoot7omNlPZWjmnFs4FDGdQo3AunwDv496NMWFiAzWgPLvsH4uECQ8QvXvCj/NjpcGoFxUmUmqhQ2OiJBIp9nyrzMUd3jeuozu2oVzPLNkdXRUtL0zQCYnOJenFBroKXO5+dltZ1z8H27CucMF9mNdL3IumPmm+++xPsW0A2ZccXlMlr+67GBQJGHOrvBNS297/hiWxWgrz8v1QxgQK77uRQOFjopQgHwmUly9fZsdblH/Cxymzb3iX733izz+//OUv/VtmHDm8a2enRggxHYkTIR4Qh3ZNSsKEXRPDh3PVEuB9+eCx0BTfgK4W9tIqTHzTPA7RssejEBwO4/Fuya75DJEoAQ2wOYTLFnNMAFwBuDJRgnvH5BkAc0yspG9f8teECbkZvahwwuJlSunFZrN5gc7hwH2PkxebzebFZrN5kVLKHqN1mVih1+Z8lj4Bv9v2xea+7HDvoGyomtea+qIsFgv7/xfr9XppfVBWq9Wi9J3y36Wmi114GCL3KxIoY2FeXqCU9r1IFJcEiu99YtvWBIoddy9fvqzmn0wJ74pyzWrUHJS//OUviQVKq3vSitwTIc4XiRMhTkfxIr6La8IX6X1ck1oSfERrOJenNZxrTJjwYAwYuiR8vyZMSrPXNnCMQrz8zDjnlrAw4efW8h3GBtDcdBBULniz7fh+DeB6TQ0VV12ndnNMurwOG/j3DkdKKXJAetHRLc+dWBhd+Dn2OtgKF3NJ2LnhvzMHhXJknqErNdwtV5yDwsKNv2OrZlb7jmtuVkl0Rr9tyVmLQgF5X7P70T769OlT2OMsUHzvE06QjwQKH19+YmCf8C4gn6CYmhw/te/Jvu7JRIEi90SIIyFxIsQDI7pg11yTKUnwU6pzAWXXpFWYeAclEibv378v5pXwAK5FmPhZ79JstiU6exeEB8K18J8posQG1F6UoHNLulwLc0s4z+TpZrN5mlLKHBNsXY0sBGu9XpsgMLfjObbVs27ROS/WNHGz2Zgb8wzAU7eYIHrWvf8zfo1ueQ7gObsuyAUTf0buQH/bvf/TLofGcmqucd9Y8mrdJchziWXfTX6KSOHfz//O9tzIPfMix7YZ2+dK+6ov2mD7t2/OyILEC5TacVbqIB+VFwbykE0mCu8qcUr3RAhxnkicCHEamlyTMSLXZAzvmjC7hnMxNlix3gglYeI7wI/1LSkJE3vfmjCJnI/a+kiY8P2WMK7ILfE5KGMDZBsEr1arfsYf5JigyzUxUULd3q2Zoe/0Pgi5Wq/XL1JKvRgxV2RznzD/zMQI7oXFE9yLjycppSebzeZJt26wbDabJyklu9+LFhMsnbjp3RX+TLjPh+HkeMuP6TvLd69lAsz+7z68y3Jwuu8oy9MZ+86j3zJyUSKHzAsZvy/wvuf3K7vvXT7fh8cLFFtvAsUfHyZQascXTwQAcR4YC5TIHa2Fd9Xck5///Of9dtFkSS3/RO6JEA8PiRMhzphaSFdrEnyra1LqPVBi1zhzgzvAW2LuWN8SW+cHXj7nZB9h4it3RQPIKM9gLBdhyoB40TVS3Gw2WZUuUBf07v5yvV5f4d45GSS/WxhUN/jnJPheBHTORS9KTIh0PUaedq93A+CmEyQ3AG42m81NSuka947FYEkpXdPzbgD09zvh8jSl9JTECrs7VkXMh4FZeJiVQe4T5M096XJQsupdoBCvzuVYTBEpJReFXTDbd8xFYSHD7kiUKM/7F4d9mUDhfdmOA19dzvb/Z8+ehccJH0el46yWf2LJ8Rzi5ScigPHwroh//OMfiQUK85e//CUBW4Ei90SIh4/EiRDHZxbXxJiSBF9zTYBtiMWu4VytrokP5+JwkbG+JV6Y2GAsShDeRZjwjHckTKIwLlsfDUwjt2RsQMyihNejG2x3omRpnd9BeSbrbfPCPpzL8j0sNIpDtjoXwkKuekGCXJT0YVP2nvTefVgZLcvCttfYCpQbcl4Gn7n7TByKZoJl4O6Ye2I5N5FAsZA4zjvZbDZNTkqLi1ISqLUwL2ArUKJkeRMo3PPE37fjhgUKi5BSTlbkmIwlyJtAefbs2eAcNhbeZUSd4z275p4cSaDIPRHiwEicCHFcDnZha21MVkqCt/u+p0kpnMv3NmhJgmeicK4XL17A7gPj3bAtjOUQwiTKCfB5B2MhPaVBb02UmDCxfBN0A2rc55gkGnBfrVarK3SDcRMm5prg3gW57W45Kd0ntD/DvTgwoWAuR++CbDabq65vylWXcL7sKobxfV769QAsvMqLlOuU0jW5KixUspAvc37IWbndbDa3KaVn6/X6WUrp6WrbZPI6pWSfd+CgRL+DF4O132vMRYn2CRYoPiGeG3qWBIrttyWBwtvY8cUipFTNzo6lFy9eZAnyLQKlNbzLiNwTPtfM4Z541PdEiMtE4kSIM8FfIKeGdHlKrkmJKDE1muVkYbJLTxMuJezDuWxABNT7lpSEiT0+pzAZG4TaLPlyuW28OCZEaqIEXeiWPcauiQ20LZ/CGi2mlPoO8N1gvQ+TssUluFvOB7skJkxMOPQD/JTSEkAvNrBNyk903y+908PPTSn1n907KsjzVp5S0v0tOnHilj453gTKmsoLe4Gy2Wyy75cbWvJvYL8RMBSYNRfFtvdumhc1vnN8TaD4/XcsdDHqLD92PL179y5FAoXxOShj4V3GixcvBuv+9V//1a/qMYFSck9K+SdyT4R4OEicCHE8Zr+g2YX4EK5JKZwrEiZRadGI1nAuK3damunlykT8OCcLA/MJExYddt/EiA/pGRMi/n4phIufjyABHkDfbJFcA8vjuGX3AS7BHdsQLg7f6sO2TEB07+fFRkIuSlJh6R/vnuMFyyJyVLrP0gsUbIVU9v/Yslqtiv1PAAw6yJtA8WWFI6FY+k1YcNT6nQDbbvN2P9rHIoFSSqTnCl0sUJ4+fdon0PPxYQny/jgB8jLdXqAAwJMnT7LjtCW8y6jloX399dfhOecf//hH8Tnmnhhn4J5IoAhxICROhDgOky5kc7smQDnPBIhdkyh5NZoFjZqylVwTphbOFTkoPMDigVckTHhwCMTChMsB82CQ73s3BBh2+47CuPh+SbCU8h1MjFjiNmgwf3V11TdbJHfgBvfVs6wD/LPNZvNsvV7frtfrXpjYeh7EWy6JuRjmNPB7YitIvBBpJRMs9Fp9GBg7KZ1Q6f8v+99MoFCOzO16vTbn5Fn3v2eVu9br9dV6vb5aLBaD3idecMA5Vl0IXeii+N+35LB50er3H94fbd8riWhOjo8Eit1frVaD0Ed//NgP8+7duxQJFCDuf9IS3hW5J5999hmAfJLjAbgnQogDIXEixBmwT8xzi2tSC+kqJcHb/ahPAc+KmjCZ0tOkNZzLlz/1oV1cRpUb1Pm+EfYcFiA2mCzF+fuZbz8QtY7i6/U6XV1dYWyW3c+411wVckuscldC5zRsNpvlarXqB/HYuh99UvmGyu0iCOFCnlNiLkwoSsxJSCmhWyYBJ2Y654LdlIGTAspLgctHIRcl+z/TtvrX0/V6/QRdLo79b+acAFisutLMpe/e7i+Xy0kuigkQDuHi/cQ7b77IQs3lu7u7SzWBYseBfc+lBHkgL8vtBQqQOyZTwrsMEyh2nvjuu++SCRRjzD2J8k92dU9akXsixHkgcSLE4Tkr16SlfHAUzhW5JjYI8eFcfsBiA5qp4VylPibANoyFB2pW3Qgo9yrZVZjYINMGnC1hXH6W3dySsVAvP6OfqHQwKJwr3SfB9+WDzR1J1Jtks9k8WywWnMvRuyWbzcYqa3H4VuaQmCDBdMcEuH+BSNQAQQgYfYalJeHDCZTFYvHEBEqihpDOFbpJKd0sFoteoCyo7wmcg2IhXqUcIe+i+PtXV1fZ/mD7ThQ+yPuPF9IlgcKixAsUOyZsXx9LkAeGDU1NoNh928a2bw3vGgvrBNrdE2Nq5S6D3ZPW0C4hxHkgcSLEiTm0a/L555+PuibM69evB9uzMLHZ0Ch84+3bt+mDDz4YhHywGGHXpDWcy5dD5QGYFyaRSOEZanvemDBhd8MPJv1AlAe0JReFXy8aAEcCBVQ62Ic+dXkVvWvinBNrwmh9SvoQLmxdiatEyeqdO+JFSH+fRAY6cbEPg/cwlyblCfT9Z+1uufHj003ebJL/7nufdN/VlYXDgdwTUO7JmFhscVH49+QwLx8COFWgeFFi+zaLEi4OwfknPkHejjUvUIC8U3wpvAuIGzQaPryL3RO/7T7uSalyV2v+XQm5J0KcHokTIQ7LyV0ThmchP/roo3BgYIyFcxkczhUJEx/OxUKlJZzLN5LzvR1scOWFCQsPIE6Oj6oj8baRMAG2YsTuj7kotYR5DuPidaABNCikC51z0uVVZHkZlncB168ElPTeuRFLW0yQkDhgp6MoRrxY2XHp34PFUXfLn5HDvDhZ/ik5Js+6v62DvfVSySqPUaJ/Vra5JjRaXRR+jevr637f8OJjDoESdYyP8k+APEGejycW/jXHBNhOKvjjupYc73PRpuaeGLu6J7uyz4SREGJ/JE6EuFD+/ve/7+WaRIy5JkYUzhXFnvsZVhvYeNeEw7m8GOHk3qgrNjAUKZHw4G1r7kmpShcLk9LA1R5nF4XzDSz8pzT7DhIkfEvlfPtkcRMmziUZCJPkkt67UC5OdGdRAOwYvrUH2Xu7z7RI95XDomR5KwTQC5XOOXoSCRQAV+v1erloSI5vcVGA4W9dC+mbU6AAw8p0YwnyJlAiwc+OiQ/vArbH7Vh4l0+Ot9t93JMIn3viiRLjWyZ3mIkCRe6JEDMicSLE4Ri9YPEFcG7XxFe02cU14SRWG2BETRZt1pQHKVzZxyfBv3jxIhv88P1oVperDq1WqzDWHhgXHlGicSRMAICFiR9o8mC0NONuYUAteSn2GuYe2N+pa2jYJXRn5YNBeRiuApct3EzROrVz88TMMem+QlMIR134vQMHpW/siDxZ/ob+3z6ky5cUTildW+WuRH1PzEHxyfEtv1fp9x173j4Cpeaa1BLk7b4JFH9ssfi3H4K7xntBwrQkx/vzhU12sHsSTYoAeWPGyD2Z2pSxROncKwdFiNMgcSLEBdLimozNLnqiAUI00+lnRccGLbVwrsg1sfU8u/vs2TO8f/8+mTCJBmGl/iYsTGqPR8nLkTDxDkiUFM3Pb5mJt1sTJj6ci12TTpzcbDabPhkeJFA2m42FcN2klLihIieEJ158iNWx8WFe7rMl/h7IPbGCAJyH0i/r9bp3TjgxfrPZLK+urrKGkSxQ4MLrWlyUknPGyfH7ChQOV/T7ey1Bnqt1AXFjxii8i+9zeNfU5HjvnjBR6Gg0WWKwQDmGewJIoAhxCiROhDgMky6Cu7gmv/71r/v7x3JNoiR4my0tJcFzKdIonMsGQCxG+D4n8fqmc16kRCIjqtrlH+eeKGPCJJoZZ7HC5YV9yFfNObFbFiboBuU2649yN3W/3OBeyLAo4VLBvTvR/dvnFJbSfyZzdSgMy/6PPgeFQ7zgXCS46mTmPq2prLCJCfvepyS9A9uqXKXfuSRQfAPPkkABcpfPh3XVQr18ta7omGKxwo4Jh3rZOh/eBdST4w1zT+w8EoWK8uRIa3gXcHj3BGgWKOd0DAlx0UicCHEidp2R28c1iarfAHFSqndNODzDZkNbwrlsPQCUwrk4pIRj4X0XeK7W5UVKaUBnf5cej2aybUAJDIWJX8f3W5OlS86JzeBjO3BeWpWp9X3Fqev1fZWubEDOi7kl3XJlAgXUt8SHch07jKshzCsBcYgXcoHS56AkatrYCRTLybmx8K6UUl9SuFRW2Nyrqb+jF7VjAmW9vs9psn2xJFCiMMTINSnlYPF9f3yV7ttxORbeNZYc790TxoQKuyeRUwvkEyqncE8AOShCHBOJEyHmZ7YZtF1cE58EzxdznoXk2UlOSgVi16Q20DD8LCqHc/Fsay0JvhTOZc+NBl6l0sG2TSlUxqpzRcIkcjaAslhhYWLrpgxy0Q2QkTsmvTDpciduFotFH86EoBoXKM+kc1v65HeDqnJZGNVZEYV4kTix/JOBQEHX38SEioW9JUqMNxeqCxHzLtWkxHi/T5SactbCAW1/8Y0bgaHTx3lUJdekJEpawru69xg4Ji3hXZ43b95kf/vSwp9++mn/mAkU668E1MO7PMdwTxo5v4NJiAtE4kSIE9CaCO9pcU1KtLgmNkiouSZG5JrwrRcjwHaQUwrnKoWecAiXvWapjLDvDh+JEF/JywaVNijcRZhMFSOW35C23dF58L1YLpd9x/QuX8ISu/sBtw26aUDel87FfSNDS4BP9h7kTlQpOBonwURKRx/i1f2flodzjU6csHAz54S2uVp3CfEc3sXfUckNA4b7hv9NbV8C4nDAq6sr8GNRiFgt78T2ZXus5poAw1CvWniX3W8N7+KQTe+e2G3NNYnyUPjcwwKF3RNG7okQDw+JEyHm5VG4JvuEc/HApxRu4md1ozwTe7zkntiALGqwGK2zHIAoHAcYDjRtYMqDWZ9/MiZWOMTKADkn5pqAepsk6gqPoWtiwmTgDLj3GvQxaREic4VtTVhSSvc9UOA6yqf7xpFZkrwVCmDRBsAS4i0P5zpRz5PNZrNcrVaL1Wo1ECi2biz/xDsiLFBqbkngngEo50LxPlvKP+FjqyZa9g3v4sdbw7t8ztqnn346CO/6/PPPi+Fdxq6Vu1iglBibLGoQKHJPhNgTiRMh5qPponTIXBOGL+BzuyaeKeFcAEaT4G1bFimlPJPIPeEEeD/jzOt85/ixPAH/2JQmflF+CgsTUHgRzez3YUvmmqy7KlRp2+ukX9I2aZ5dkz6kC3kvk0uBP/NAxIES5NN9vk2fj2PfVXdrj/cCZUEd49FV7bLXtvyf1t80Eiilx8aEL5ALFA7rAvJ9eEr+CZCHd/ljrDW8q3R8A+MJ8r56VxTexfBESuk85rvGe7hrvAmUmnsyg0ARQuyBxIkQR8Rf1EoXwTlcE+bQrgnfRj1LonAuno31AySfFF9ruMjrSrkn3ilhsRIJk1p4lz0W5ScA5WR577ZEwsScjuVyucA2nyLLNwENvEHVqGhb66pug+7eLfGcwAnZJTk++7zkotj3lZVa7pY+1K37nm7YObHvihPj7ftit8R+o9b8E3/Lz+Vwrmi/ifrq+DLXpX3aN2j0x0l0HJWOubHwLmDomLBYGSstzJMdpfCuknsy1vfE2Df3BNg7/+SSxL8QZ4fEiRDzcNCL0d///vfEwmSMUulghi/+h3JNxsK5eOY2msVtCVPx7knJFYkGduuuKhLPZJfCu0yYrFarwYC1lARdGrh6YbLZbKx61oLDjUCuSUrpek29O9D1MUmuOhc6YZK2uSb8flk41yXAn9lX77L/kyqS9Q4KfUf992W5J3BizhwUEw4mUFhERr9p5KbVwv5qbhxX6uJ1JqK9GOHHfP+T1vAuPxEwFt7Fkws+vIuP+znCu5iW5Pi53ZMxFN4lxOGQOBFif5ouQq2uSYQXJlNcE4Yv8lYZp9bXZMw1sUFILYSL70fhXPY4d68uhXMBw/h6dk/8oC1KJK45JbXwLu5LUZopH0uW9gLFBq8ohHOl+9yIPpcCWweAB93WkPAK2zK7vWsCKhV84fD/0bsnFr6G7vtK28aTfYhXohyULv/ker1eX63vyzMPkuMjd6ul/4ntK77HTSRQgGE4F1fq4nW1/dr3PwHGw7ssBNIeq00S8KSCP459c1VmaniXZx/35Je//OWoe3Kk/BMhxA5InAhxBKZcxPxs3j65JqWGi9FFfxfXhKklwbeEc93d3SUWKTWnJFrny63WusCXREdJmHD8f23GvCRWSiVqV64TPLoyud1iwqSvRNWJES6Na07AFSWHc/WpfmDdfWX9AP/SFiNwT1L3P5vj1Fc3o+/MCgiE7gkowR5AqYhAWAChJEC9k1YKA4zcEi7SYPkrLERsn+Z9s6W8MOdl2eO18sIc3hUdv+aY8P1dwruAcnK84d2TKP+ktXIXM+aezFBeWAgxEYkTIfZjpwvXKVwT9xwAcQjFrq7JWBI80BbOZdW4Sl2vbYAVuSc8ULPtfWJxySkZc1PGhEnJObGBbSRMbMALEiidyOgrdC26viZcfYrKB/cVujoxs6TXMnehmMNxSSQK77JVHAqHe4FhvV3MTeornLnvsHebyKXKnJPujRYsTNbrddFFiW6BvFpXJFBK4VzeSYnyT0qJ8mPCvlZe2HoL+fs8wcD3gTzfbEp4V809sXMTd443OIduDvfkgOFdl3vACXFCJE6E2J2mC88+rklL6AFTqtA15pq8ePGi6pr4hmrGPj1NbNtSOJdP8mVB4t2TMaeEH2txSvw2LcKkNFjlwSw/RjP+fRK8lQ9erVZXq9XqGoD1NcmESXebdYEHsFwsFoOGi9jupw9poJQ8naLoq3d594RKDPeNKtl1YmG3Wq0W6/V6Qa8dVlmrCRPeHzgZviZQbJuSUPH5J1E+1ZhrUgr1MiHCEwi10sPWRNULEk8tvMsnx7N7EnEo9wTYr3qXEGJeJE6EOCCRMGm90P3mN78ZXEh3rdDlngNgmmviG6vZjCgzlgS/azhXNBPMAy0WKsDQKYl6RZTCu0rPrw02WxPg3Yx6NjsP6muyWq363IkuEb4P52L3BNQFPnXhXDTAZlFy8pCsuRfC/k9uzNj3PaGFhd0TkDBJW5cqEygmQHCfC9T/dsvlEt5NqQmTKB+lJFA4nCvav6L8kyhRvjUcko8lFiIt4V3AdgJin/Au36QxKi1cc09+/vOfT3ZPouT4MSRQhDgeEidCnAk8c9dywfRVaVr6mszhmthMaOSa1BwUXmf3p4Rz8To/2KoJEgChi1IK3SoJExMfvmdFawI8ukEuOmGy6hr/gZLh1+t1n2uC7az/deoaL6YulIuWvqcJYseku/vgXBOg3vdkaQIvBSFx3a0VGrCwOCtJvOCl5HrVnJOxcK+SuGWXpCRUomT4SKjUSm7bOn8cTQnvMvekFN7FP9gU9wQYnpOAbU+mKZW7pnKgzvEP6dgT4ihInAixG6MXnH1cE2AYfuBnAEsX4J///OfFviZzuCZR+Aava0mCL4V2AfVwLu+eTBUkvE0UulUK5bLn1ITJWIK0CRQO7UEh1wQUlhQNrrlXR7pvJpi5JlY22HNqx2NGx6T/fyi3xhwPKyncFxTg79Ddz75H756Y0Fh1DRl9aNcuwoRFhu2HwDSh4vdVvm9Cpdtfw3LbNSdlrvCuKe6JLy3M2Lnq66+/Ttw0FmhzT4C474nCu4Q4XyROhDgAU4XJVNfEU7swG/7CDhzONYnCuWrdqL1rAsThXLYt55nwYzVBYgO7MUHiX3dMkEwdmHLpYGwHwdZrI+sIj7x0sPXu6JPg0YUjgVwTXHhfkxokVJIJE/6fQc0sOyckS5DnMsygvJ3VanW9Xq+vFovFcrPZLLsmmPz7eGExEBNThIl3QXYRKpFbEuVYRY1K7fvcNbzLOyYc3uXXGd498ecWnxwfuSfA/Xlsl74nteT4Xc65QojDIXEixBlhF8ldc01qronvBs/s4ppYjHnkmvj7U5PgTZCMuSf2HD8os0EeCxIe3NWeY0wZZLYOUM0t4YH0Jm+4eNXN9HOuCVfosv4dJmK4E3xfoeuhiJEx6P/0os9KCvffJ7rvEfn3ebNer28Wi8UVgCsWKNgKHaN3Uix/ZB9hEgmUXYSKd0sADJLl5w7vYsfEh3fV3JPXr18Pziml0sLAtvcSuydAPtHS6p5EzOmeKLRLiPmQOBFiOtULzT6uyS7YBbmUZwLkF/Oo6SIw3TVh8THmmgDtSfAsSHyIlzEmSEqDuJog4W13FSa1gSrnK4AqdHUz/H3jRXQVuqiqlLklfYWpzg0Y9DUxHkJfk7EF3XFo7omB3DmJcniyvJNOuPSCj0LsMvckpTQI7wLKZaT3FSitQmUsdBGYJ7zLjkm7//79+z45Puomb/drlbz8OcbCu2yy5Lvvvkv+PGVE7ok/B+7jnux7XhZC7I7EiRBnwr6uCYDQNfnXf/3XgWvy2Wef9cnxkWvy5s2bbIbz9evXRdeEq/TY4+/evctmVtkp4fySKAneCxLLLYnCueYUJHMJk0ig2H0Mk62zjvCWI7Hoepss7ruZs0Dpw7m6hV8v4QH1NRkj+B/t/+fvpM8nwfb760VKF97FjS7NQek7xq9Wq8Vmsyn2qwHuQ//8uuVyidbbMYFS2ueZUtGHOcK7pvY+KQmSMfekxGeffdbkngBtIa5MyT2pIfdEiMMicSLENA7imuwa88yuSVQ62OeZRInwQHs3eBMjpfAtdkqi5ovPnj0buCbAMAmeBYl/LArVKiUORwO5mniZS5iwKIn+xjAR3sK6rlNKfW+TdVehy4d0ddsPQo+QlxB+DIMh/l8z9wTbyl1ZuBwnw9v3zD1jUkpLygEa5J5Ev3P3nr3gMPeq9dae11I9rtUt8QUfdgnvYveEXU6ebLBtvXtSKi3sMffEJ8ezewLkTq8JlFevXvWvWQrvanFPTKDIPRHiPJA4EeKM2Mc1YWq5Jt41+eijjya5JoZ3TbhqT8k18SKlJkhsHT8WOSNegLTE6B9DmAQz7D5MyMKOljZzb+Vtk6so5UOPcD+IzlyTqELXqUOvDr34/zWo3NVX7+rySrxAyb5n6n2y9OFd5prAJchPFSL+dr1e97fsdBhThQrv8/7YaA3vYvek1H9oSud4IHdbvXviw7tKkyXR5MrcpYX3TY6XeyLE/kicCNHORbgmHM7FfPvtt8X47RJcYce7Jt5B4cEKh4CwILHteGBUEiQ22LLHIiFi4Vy7CpJDCBML0/EDWBt8opAIn7rcCBokc36EFydWocuS63nQ21ezeujw/+ord5F4y6qgYVi5qxeGKaUrq9zViZrFYrHIRKXlDc0lTMbyT/j/LTmCJbfEHwtALvhLomS1WmWhluyK2Do+nn1yPDB0T4BcrES9T3iS5KOPPmpyT6Ykx7e4J56Se6KywkIcDokTIc6EXVyTUhK8XbCjCl2trokluXPlHcNX6OIBia3nAY1PtAWAFkHCj3kh4gdf/D+2DOL4dkp+wNithemwMFlRs0XE4VxXKaVrzjFJXbnbROFcm82mFya02ID8QeeYjEH/f+aegKp3wZVpRpcknyj3xCp32e9T6ntyCGEyliDfIo7HBAsfX1Eeiq1jd6XknvD9llBPX+Gv5p4AuYNi563nz58PdnIO72Ki8C7jkKWF5Z4IsR8SJ0K0Mdk1qTGXawIMk+AjYRK5JmPVuRgbYESuCTslkWtSEilekPD7+ce8IAGGAmNXp2PfQWbpdrlc9rkHPtckUYUuy3dYr9c3lgOR7sONeIafmwVyJanMNem+vl6oPKIlAcjck27JQru6789KNWd9ZLrvPXOoukIFC78sFouDCZMWgdIqVEqChR0SfzxG6yJR4it3ldwT26bFPXnz5s2gnLm5JxHR5Au7JxHmnkTwBBGfm+WeCHFcJE6EOBClC1d0oRurGDPFNfFwnHatQheA0DV59epV9nql8sB8nwcyHNplRILED8J8yEn3HgDahUgU2sK3HO8/t0Dx97ENC1qic0/gwrlAPTjolvNMQtcEeBwVumq4/33gnrBAwTZMbiAEfXL8xnWNN0GLrq/MnMLEO3Fjjt8YpX2fHZKaKPHJ9gAGxzIf66XzQc09sXONnXs8u7gnpepdU0oL74vcEyF2R+JEiHFmdU2MmmvCF00/0zfVNQHyJHig7pr42UwbNLx79y69ePECdt8eL1XsGZttBXJBAocNkEaSzKtMDeeaOti0sC27ZWgWfzDzvt72NPFVpK5ZmKRhInzUHLAXKDjAoCft4GQc8z35adunZ99NmHtiIiRRw8tESfEgQWh5JxaeZ2FdcwgTHxLIz5mhCEO0zw/Cu+z4GxMlpeOZywsD9b4nQC5WPJF78uzZs8H2P/nJTwDUm8u2TuCUUOd4IU6DxIkQB2BO1yQiuuj6BHggDufyrsnTp0+zmUvuBs+uyYsXL7KBRotrAtwPap4+fdr/bYOjlsaKY0Jkn8FbNICkzzgqVMZeD3mJXwsHWi4Wi6x08GZboYtv+wpdqetrkvJwrsw1AQ5XmWsXjvmeI2KFQ+kygdKJkr6cMLalm02wXJm7Zc7JcrnMwrq6150kZnl/btnP5izW4AULH4NeqBh+XTTJwGKkxT0xSu5JLcTUJlkiUbKLe+Lx52MTKLuEdsk9EWI3JE6EqHNy18QncpowiSp0AflF24RJzTVh2DV59epV5prYel8q+Pb2tr9fSpz1ZYNtHQ98bm5uip8L2E+ITM0z4Rnt2ja11+sGlov1eu1dE57Bz5wTuOaAQNZEMKvQ1Yme1H1EQIMdIP8uEtGHdm3yxHh2p3pBuMlLOw8S423ZUHPGVudkSi8UYOvqXV1dNd2WKIV3RZMFkVBZLpcDUVJyT25vb0P3hCc4au4JMAw5jdwTC+/axz05ZGiXEGI3JE6EmJm5XJNoZq/U/ThyTaK47Jprwr0HfF8THlRwLwMehJQatplIicqUchiJHyy1JveODcpKtAwkazPcNWGyXq8XNMAcCJN074L0s/dBaBcPlK+CgfGj7GsytvjvonM3st8g5bknVxtKiGeBuNlsrpfLZZ8Yn1y+T+pAY+7JcrlsckpsW2Ab0tjtU8VjgpcpVbyYklCJ8sO8KPGFL0pOCk9yAPcTIFPck08++QRAPtli1BozTmUXN7uE3BMhpiNxIkSZg1w4WlwTEyYl14Thi7FdoC0eG2h3TQwL57JBAs9wtuSa8AyqhXOZcwLElYLMNfG3pbKoPql9F9cEGA+riXIDUqoLk1KuSeo6j282m+Vqtepn5tElZltIEbZVo3rXJFUqdHUD8+QH548R/i7od+gFSuoqd6VtqFzWVwaU60Pr+8R4K2aAQKSMuR+2L03Z1u+3JWGyj5NYC+WKilbYMWvHdunY54kLntDgiQ6fBG/Ora23yRObTImaMEaTMJ5dusYzY7kne1bt0oErhEPiRIgdiWbEDplrUkqEj4jCHCwsYsw14TwTG0RMcU3suVHZ4FopYb69u7urVtmaK5xrLMymFLNfEyYIck3QVecy52S5XF6ROOEu5dxw8Rr3oVzqa7ID9P0M3BPkyfFX9r0nKjO82SbG9wJlsVgsLe8EFNaFQu4JEBd08Nt6p6S030Uu4dTwLo93LKPiFCxUuLxw5J5wc0YL+fRhoVZYA8jdk1LFLqbmntBrHuTAKOWdCCHmReJEiJjJF6GW2bO5XZN/+7d/6+/XXBO7oBsffvhh+Bn8IIEHEbUEeC9S+DVrserRQIjeo3rbGoNvtyWXpBa+VRoo1hyXboa7n1WHEyZAlpDdl7G1ATENirNcEyCv0GXuDx5nX5OxJQHb6msGSJx0323WlDF1jS/Nxdq4yl3r9bqYe8K/i71/ty+E+5BtW3JK7Nb2X3M5WkT4FMEelSWOutRHooTdExMl9re/zxMbAAbuSSm8q8U9qVXuKnWNH2vKeMTQLiGEQ+JEiAMTNVwsXfhKFWSiXJN/+7d/w1dffZWt/8lPfjK4QH/yySf9Bd03Nqu5Jr7xor/vRYgXLCVB4qt5Ra5JqQGdz0dpXWyQWHJJxsK3/KDStotCuTjvBJRrslgssr4mttiAmMOJumWJ+0G0VZpSX5MJuO8mc09SSosu0T0M70pdaeHufl8xbbFYDEK7TJSs1+tiiFdN5I45JV50lF5vlxDHKLwraojq+w6VmjOOuSfcnNG7JzX8ZIp3T8Yqd9WoNWVkFNolxPGQOBFiB/xM2L6dgv2sXc01aU3yLIU98IU+SoLn0AoTIy2uCXA/GOHBiokNLiUM3A9ibCBUyjcZq97VvX9/O2UmuftsVZcEiCuEeSHDr8EipVu3TF04EKg6F+eagMK4/Ew9AtcEeQnhgw1qZnAvTi2e+DtiAyWq3HVFeSdh5S4AV6vV6mqxLQXdO2NelCwWi9GeJUC8f7FTUtrvohCufcO7jKgZqi9g4V1PL0q69w/PGSX3pJYc7wt57OqeePx51hNNIu0a2iX3RIh2JE6EGDLp4lMTJi2uiQ/naoHDuYD7CzKHcxneNfnwww8z14S3LSXB28CiVEKYtzGiwYuv3GVwpS6bnY2qd41V8SoNzkrio8Ul8TPb0XY8AOXBKlyVrvV6vUx5N/ishDC2IuUKQBQ+lFXomlM8HFpQHPqzjv0fKcWVu7AN7+I8nxv+Tcjhukophc4JnEAxh83nl7Awifalksj2bop3D+cI7zL3hH83myDgAhZRiXCefLi+vi5W7qq5Jx7fDHYX98SfJ31olzFXx/h9J6mEEPdInAgxkX1mwFrCufxs3ocfftj/zTOAHNLlZw2/++67NJZnwq6JzVQy0QynX+f7nEQNGL0gsQFNlITbWrVrSgI8sHVJaiE00WOcE1ASOd4t8cJks9lkzslisTCBknUlT134UAqaLiYC6msyhf67ct9hX7kLeVU0X9Z5ULlr0VVcgxMoLEpK+SX8YXzRhVKIV8lNGcs/AYZCvZbHFYV3Rd3jAcA7Kt17JB/qWXJPouaM3j3xTWGnuCeGD3uNmOKejDVkHENlhYVoQ+JEiJzZXBOjteFiK5FrUtq2lGsSiZGaa8L3vQjhZHggd024lLAf0HgB4gdGkVPCg6WSU8LCJHJJpsT/2yCSw7ciAWQihfNMOnHBSfAcInTjBsH97DxcOBfU12QW5yfV3ZOl/T7+N9l0PU/sN8Q2DKwXKfa7r1arxWKxKOYqdZ8jrBgXhX9dXV0VQxZrbiEfB6W8En9rQqUUVmkTDV6URAUv2D0pNWTk+7yO8092dU+mJMYbck+EOB8kToSYwBTXxM+uHcs1AdqrcwG5ULGBQS0Jnp0Svl/qbeJj1qPQLV5X+pyl/iZ+se1rLgkwHLxFlZN4wFhyX1ikdNtmrgkLFJfXwL1NqrkmUF+TyZBQSSZM+LtEoawwunC79XrdJ8QHVdQslyhKjC86GVEoYFRYgZ2UmisShTnW9vuoMpc/rvhYrJUXLhW98KKEzx8l98TCu6L8N3Z4d3FP5igrfET3RAgBiRMhmKO7JlPyTIA21+T29ja7cFt/E++a2IXf7vMtUB5I+D4nnAhribE+Dt0EyFjTxZubG5Rck+5zABhPhOeRey3speSS8LqxnBN6P19edplSWq5Wq1LDvz73pLvfz8inoEJXyREQbdB317sn9j2TiOyT4Om3GYR2rVarzDmBEyi4d1My1660j/qwL3bqIoFxdXU1CO9qcVN8qBaLDh/mFRWjMIckEiXsnlg5cXZLWhoy+vCuEiX3xNjFPZnalHEMuSdC7IfEiRD3jF5M9nFNWqi5JsyYazIFFiPsmthMZikJPuoK7QVJKQk+qgbknRRbbEa3lhDvhYoXFPyYdzyArUDxg8NoFroU+gVKjF7cr1ym++TpvnQwOuck5SVrB8Ikmo23z9V9tb1Q0dIc3sXfXQ99z8vNZmOOSC8kkYffXS8Wi76kMFxol3u9sKKbFxq1fY+39yGLJTewVrWOc1Rq4V2lct583jAHlIXK06dP+8kJ247dk6ghozkkvI7eY5J7wtUJ93FPShNGU92TmkCpXEskaoSAxIkQwBEaLkYVumquyS9+8Yvs73/84x/pUK4JkFfqAraDBiB3SiLXxLZ7+vTpQKRESfA+fKs1CZ4pha/UyrBGA7xuQFmcvY5Cv1wyfJ9jAOeaRCFdifIZUiFcyM3G2yw/gEHvDtFAIFSAStd4+02oSpfPQbH1fWiXCUorJ81ixOeXmJhIKWUCNwor5PCuSJjYPl2rYsfHTykhfqyct92acOHjNxIl7J6wKInck1JyPJCfh/h8dUj3xNjXPRlD4V1ClJE4EaKBY7smf/3rX2d3Td68eZP9HYVy1VwT24YHE+ya2DobrERN23z41pQkeF7vezj4EBcgbmDHM9YsRgAM4v5ZuDiXJHv+arVarFarrBu8CZNuNv7KZuEpx6SfkbfZeHSJ2clV6AKFdUEzq/vA32HmniSq3GXuCajUc+pyUBKFdpnTUgrtYgHMYsU+COeXlPKdfKK8D+/iddHxYXkptWOp5Fr6yQRftcvcE56MYKESdYxnJ2UsvAvYurlR5a4PP/wwc08++eSTi3JPhBBlJE7EY2dyONccF5xaEvyhXBPfFd5g1+TFixf9bCUPHtg1AYYVu9g1MaHCYVy1JPimLwz18sGlbdgt8dt7MeIHgixcvJixbRjkA9SwSpcJE+T5JkXXRBW6Zg/v6r/DqHJX2gqUPrQrkTAhcXkF4Gq9XvehXV6kgEoM2+1yuYRfl1IKwwV9CeuUUugMRjkpJaclciFb3RODJx64apeJEg7tjNyTWngXE5U599W7apyLe7JjeJcQjxqJE/GYmSxMxpjSdLEEuyYsTGquyWeffTbpc5Zck+i+T4yvdYS3gQnnk9hjtVCRFteEP38UW2/bRI/Z8zgZOeoQ75PhWYxE4Tk+pIvzTTb33cezXBN0jglcN/huUJy5JlCFrlnh77BSuSsTlvZbpbxppv1tVdWuvDDhfYP3HZ9fYj9otL9GyfOROGcRbu8RPXZ9fQ12QWrHGj8eJdBHpYR9vpl3T/g80poczxzKPfn5z3+e/T2WHD9n5S4gvMboIBePHokTIQpEwmRu18RTSoJnopnAb775puqatOSalFwTIJ/xBIYN10yk+Co+FvrBlYJKISMt4VylHJJSxaIoJMuLEZ+sHM1u8/NsW2zzS7I8k81ms1yv14PStCDHxEKFaJsl8t4mfSjXJQqSMRcjWk7x+eAqdwEwB6T/7UC/nytocA0qK5yotPBqtVpwWBfve16Y2L7p81FKTt9YsQfbxj/mw7t2zT/xCfP8vUbuiT9XePfEQkffvn2bdYzncxOfs+Z2TwCEfU+A+rlaCHE4JE7EY6U6GtrFbo9ckzFq3YnPzTXxZYOBuCu0r/rDj42FjEREXaxL8fel/BIfpuXFCA/sIjHi79t7dIPALBEeNKMOGtzSgPYmbZst9q4JkOcs+M+yy4D/VMsuHPHzZYN9A7lz0od3YetyRc7JteWe0O/PlduSCRW/D9X2TZ88H+VI8fNbQhxLx5KvijeWe8K/2ZMnT8DHek2UdO87cE+A8vnH8OesY7knxr7uydiklsK7hMiROBHCUbpQzOGa/OQnPym+Rotr8vz5871cE37erq5JSaRwZ3imJVSk5prwfV82mGeKS+VWbZ1tF4XNAKEzMpjpTimlFXUBxzDHIOwKT8nUg7CubkAbVujaZ7AvyrjvtXdPsBUY2W/YiZGsahcoX8hyT5DvC71A8VW7Nq7qmxcmvA/6yl22XSm/io8JL1b8cRWJFqDdPfGTD0AsSnZxT6zfySHcE5v0aXFPSpSa6goh9kfiRAhi1xmskmuy6wWs5JoYu7omkVDZ1TWxdTxbCiCbSeXY9BqlEBO7rfU3iWaOuVGdDfxKCcd+cMjbcFlYGzjSLHbY26TLNelL0oK6jNOMexYOhG3FKPssvUCBEypaZnF1+Lvtf1/6HcIy0AA4KZ4FSph7khwkPAbiuOTecajimHPYcnyY+2HHVhRCOdb3BMirdpWc0jH3JGru6u8bc7on0Tl1au5JxIy5JxI+4lEjcSIeI5NP/Pt2gweAX/3qV9nfHDrgK3RFzOma8Lox12RMpNgMapQsayEhY64Jh5ZEDoq9XhRfb49FYSw8IPTP5fKtJUdlsVj0r+FCchYu74QrNmWJ1GkrTPqchUQJ1bUKXcGgWuyJ/05T2lbust/Uuyf0G/bVu5CLkzD3BNT7BFS9i/NHon46Pu+ptO92nz8UK5xjwmIF2LqZUThYCxbu5d0Tm6gYc0989b8x98SouSe+9wlzaPekJZRXZYWFaEfiRIiOfV0Tj3dN/vjHPxYvTi0VuoyprokvyckX/BbXBBhW5fKuid3yoMVExViISNRs0SoL+UFUrTIRkIsXG+GXZp9t8OcHhyx8OByHZ7+7AWKWa5LINVnc9y7pw7dspn3heprAVegi8dN//KYfWewC7yK96AQlx6dtzxPrVcOC8yalZEK073sCyj3h/SRy4Xh/YmHi81D8fu7LDJfCGu35UU8UX1Z4intix653T3zPo+69e1Fikxqlvkml81HJNbFzWtQ1/hLdE4eOffFokTgRAnVhcgjXhDm0a8JEyfCtrgmQixRutmiDDR6sAMPk+LH8ExtYRdWExhLh/eDO55yUZqV9OAyQJyXzYJIGjINcExMmIOcEeTJ8P5CFyzVxr5/9ZqkhVEnLzuFd/Xds7gn9vuaGZb8pOyguB+VqtVr1AsUWE8K8Hxm2r/G+GSXNp1R2WbrjbBDyVcvBsoT4yKn0kwbRpII/pjmEM3JPWJTM6Z54zt09GUOJ8ULcI3EixB7s6pqUqnQd2jUBtl2XfTd4e3zMNbF1NkPKg5Eo1KMVHwPPAyYvRqJu2DyT7AdxfqYZyJ2Xsf4mXpTYfc41SUF/DDjnxB7H1jkZ5CeYQKHxqTgA/js2rYCRAgfoSgqzWDFHLKW0XK/XvUBZLBYLy03yAoWT4r0wsX3Uh3F5l6X73JnQBuISwr70NodMsotSqtrV0jjVuyd2bmBR8pjdkx1Cu3QCEI8SiRPx6Dm1a8IhXRHHcE2A4aBgzDUBtrOjPGDZ1TUpDZamJML7QVo0uLOZanucBY0fKPqQLprRznJN1uv1IHk6peSdk+u0LSHc55p0r2fLo8svSTs4HYf5GNvfgX7jQVnhxWJxVfh9s9/Wi0+/P3FSPAsM2xdtP/bimo+DKIk+clZ8zgpQnwzwx2Gpx8mYe8Ku6lT3BLjPhwP2c08++eST/r7cEyEuA4kT8djILjr7XAjmdk2A7YXyEBW6gLJrYgMCn8Q65prQe4AHKT42vZRnwn+XwkyA4UzwYrEYhK2klDIHxAsQHxZjU+Y8KOTBn8FCxRKb4WbXQYnTiZLgkTfx84nTlttgAoUH4al10H7pSysH/AzJvUfCNu8krNzFCfEmRk2g0Pb9PtIJgix8j/dL+8FZXJdyTkqhi/Yafp13H/26Uhiln0SoOSaMuSd+ImOKewLkEycGT7C8fv266J7YZI1N3sg9EeKykDgRYg/2KR3sXROeuTMOVaELiF0Tm8nkviZA3TXx4oWJmrj5JUrQtWpDrTH0NrDjpHcWILVQGL7PM9QcRkPb9R3hQQ37/ODVhXINZtbp+dlsPYV0lb5ScQDSNqRr4J74yl0UxpUJ0cViYYUQrtbrtRVI8L91H+LFAsQLZu+m+BBFDu8ChiGNtq7FbQSGBSiipeaERu6JwcUxWtyT7vP0f9/c3PTnM3ZPPG/evCk+5t2Tn/zkJzt3jS9xYPdEJwTxqJA4EY+JSa5JbYartSKLb7p4aNfEX6BLFbrGXBNfMpgHFVE+SeSa8N9A7Jr4gQ8LD9suEhvROh7E2ePR7LMf9NlzeXsWJXAN9eByTRCIkuScE67SBVc+mD4/D5L3JrU7B0cLqZrzM838f2XOlf3ecJW7SID0uSf8e/uCB4vFfUnh5XI5qMjmK8pF+2Kp1DVvP1YMopanVXIqI2eT//a3vhBGaeKC10XuiS/KEbknLFai8K4W98QzpWv8idwTIR4VEidCzMQ5uCZ2G124xyp0Ra4Jz3ACZdfED06ijtJRnokvHwzkCbu1md+rq6tBGAs/Xorb55ySaLYa2A4WTahgG5KT5ZqsVqswz8T93YdzoSsd3C1Zsj0l6p+VoDjXzzQH/vO538L2h75y13q95q7xff8Tcsqy39oECjtu9pv7KnPsfqSUhyj6/ZIdQHYWvSCPXEZfVtjWGVE4Vy053vc88ZMXVtWP+xUBuVCxc0+pMIcJkghuxjjFPeFbpsU9MYHiUe6JEPMgcSIeC7ONjKJu8JEw8TNrx3ZNOD57SoWuyDWxdSXXhJdo8FIL5+JQEi51CuRiwwZcPkTLh6mUEoR9iIwvKcxCxj+nlGvSDUL7cB7kOSbsnvSD1i5Zuh/82qA9bfMdxGlITkhlv3kqVGRLKWu0mbkniUK7FotFJnRZWHC4lu1vpVBEFua2fUt/n9I6L2B849N93RPfpLHUM8kmRXjChBvEvnz5sj+nsVipJcd79+T29rZ/ns89meKeGDX3xK4Pyj0RYjoSJ+JRsk9IVyul2bVjuyavXr1q7gZ/CNekNLjhdZYQ75PebTsWDjYQs3UABmWDS1W5gFzclEq3cp4JDyThck3gBqp0ewNXnSu5JOnudUyQDH7vNMGR0DKfq0POQ+aeJBInqXNNkAvQPveke6zve2IV3aysMP3+gwIMvlqXL+LADmD3WkXB3h2vg8d9gYnVatWLFTsmS32ISn/70E5/zuDKXXx+sUkQAL17wv1O7LGxBHlg657YuRAAPv74Y/+0jEO5Jy2MXWfknojHisSJeAyclWviSwcf2jWxdSWnpMU1sUGHf9+prokf1PAAiUNLauVQObbeV+WKqhn5AVyU9G7w7LPd2mCS8gZsNvyKFg7t6Ss5YShQFvT6mVPS/X22IVAPne57T/dpIv3vkdDlGMGVFgY5ZbxEzgk9vxclHNJnrgqL7shFAVAU3l7IRGGP3f8ZJsR7scLH6i7fp2/QakJluVwORIl3TwDs5Z5E4V0+98QS45mp7skvf/nLvdyTFpxA0YlBPAokTsRDZ3AyP7Rr8uc//znxrBpfzHw3+FO5JkCeDM+uCYdx+c+xr2vCWIWgsfLBNpjiuHp/3wb5PBPtQ18it8QPBjnPxNZh26ciG6SaQKESstebzcaSpG3g6l0Tu00A+LNZh3JxBvB+Qy5K6JqlYVW2sO/JosO/NrsmnBTv92leH4Usch5VdGxwuKLP4eJjEMgdTQDYxT2Jep74CQ47n8zhnvhywnb73XffJXZPOPfEGHNPPvzww+KxGTkoc7onQjxGJE6EaCRyTabiw7l2cU18mALPEnLtf3ZNeJYx6sZ8e3s7ECTeNbFBhtHqmpQGM2uqyAWMlw/mXJGSAAHissEc7sKDPh648fPpsQW99mKzba7HVZt8o0VftemKqnNlA97kHJJ0BuFNj3kB0ItE+m3638v2gc1mM3DMUp57wq5alnsCck9SGormlOIO8ra+VuwhpbjXj23LxxkfJ77pqe+BYuu8aKnlndTCvMw94X1/X/fEU0uOr7kndk6uMWfuSQtyT8RjQ+JEPGQO7pr4GbIprkmEd00+++yzgWtiF1YfX+37mrBrAtzPOkYlhDncywRJ1LvEQjSmuiYMD268a8KDJF/+1J7Pg6xIgPiBWi3nhMNqbOBnz+m27fMDumpLy5TSct31sAANPjsxcpO6XINuoNq7JokaLqJzTLDNaQACoSKOjxMq9huZYLEqa9zf5mqxWNTKSF/ZPgNy4BAIFBYl3bosFNFX8YoEuX3W6DjhjvJ8PJhY8Q6mfSc+L6xWuatUsQvYliGf2z3h81zNPQG259DIPTF4ouhY7okQIkfiRIgGTuWamDAxasmd7JrwjCLfL5UQLvUk8K4Jz3x614SfO1aRqzRbWysfzEKDZ4R9zokPcYnER/eavetir2WDOueWLKgkbC9K1ut1adacQ3rCposdyi05Y0io9GDrfGTFEJLrdZICByWRe0L72mK1Wi1ITPf7JOeS8D7sws0Gx4Bt5x1GdkvsfyxNDABxD5SoDHhUNty7JqVzyBzuSdRs1mD3pHbu9E0ZS+4JTzB598T3tGJUuUuIaUiciEfDsSt0zeGaGN9++236+OOPi66JzRgyP/74Y3r58iWAoWti29ispf0ddYK3PgVRKWF2TViMlCpyAeNx7v7xyEWJEt2BYXKwFx/stJh7whSclAUJk8wx4VnzIJwnqtCV3GIf5+QhTVoGrgmC3ysrLYwgOT5Rx3jKR1puNpuschdcU8Yx18QLahYfHObFBSFSyssMR7km3XlgEFJpj3OhCu98RvkmKMDnkBb3BMgdXj6HvX37tj+3Abu5J1ZWOMo3KbknvpjJGHO6J6rcJR4TEifioZJdFPYRJiXXJArpKr1GqXRwi2tiF1OGZwT9DGLklNRKCAPbwYEJkqiviXdNfOKrn0Hl3BIWG/Z6paaL9rjPPeFBE8fVl+Ltk40yO+w1bXDnB3teqKDQ1yTdh+l4p4ST4LMu4YmaLvJnoYGwOEP49/H7RUopc9E43wgkUFJK1+v1uhco6b7LPBdWyPYL2xdZZHOIog/tYiFij7EYAXLxbseY/e1DvVisAOUS395N8eFdY6WFuTFjVHjDO7mcJ8dhXSX35IMPPujvn4t7YuyTe+LQyUM8WCROhGigJZyr1tfE4y98NdcEuL+osmvCt746FzB0TexxvshHs5U2uxkNIliIMBxvzgOV7v367aJypTZI8oMgG8Db4MlmcCPB4sO4eOAW5ZZ4V8WLku4zZfkBNNt9ZbPiCGbLE5UNRlc6GM414VwBrtCVZp7917KzawL+bWw/sd/PftPuts89SSldsVjtFm7QebW+73WytH2r2w8Wts8bvF9HYYhRLortUynVc63s2PQJ7/Z/R+KDj9PouAbKyfH+XFFq5ho1aLTO8fZ3q3vyww8/ZOfIEnaeLbkndp727kmLE260do1X1S4htkiciAfPHK6Jx7smv/rVr7LHS31NdnVNxsK5/Aziy5cvQ9cEKDdbZEFSS4qPZkRbXBPf6C0KH4kqCdnr+eR3H87CgqM0qLPXsr/9gHC1Wi1Wq1U/UgRV6ErUgI8Sngd5BijkmnSvZ2PF4qBYnJbod6Fxf79foJB7wvsD8iaNV7QfZc6J7c/RPmliw4Q07/OGLy1sH9aHMfrE+Ci3a8zhLDmi7JhwcnzNPQG2uScsWKwwR0tvJj732eQMkLsndp60ssJ2XvU5fd492YVDuifBtUwnDvEgkTgRD5HmE3bLbFWLa/LHP/4xfJ25XJMWLJyLQxxKF/R3794VXRN+zcg18bc8+IhmWYE8RMvHspfKB3sXJbrfOiiz+5GwAQA/KAS5Jl0IjrkmltychfKkPAk+rNCF7cx7Simpr8kF0O0Xtp/wMqjcBep74kRKX1IaLheJK3fxPu2LNwD5/utzUUoiHYjDI3kywFe2q+WGsfMSuShGVFoYyBszcu6Jnxjh8xC7J8+fPx9U7mL3BMDAPRljF/cE2J7bfWhXxIHdE51HxIND4kQ8aPZJIvzDH/6QoovJFNeEOaRrwjOG7JoA9xfwqNkiUHdNvCDxfU1K4Vy1pooGP87rePDlRYq/70um8gDLh7PwDDO7KixK6Dm9KEmUZwIafHKFJrjZ8W6bQU4B1Nfk4hb/W6HinqQu58iLVl/BLdE+xfFcJlTo7yzM0bsmUZ5VSbBwblaUw8XHYKmqnj9+oyp8Ub4JL74xYy3Hjd0TO2e1OCnePfHnyxb3xOMnlMYS44/sngjx4JA4EQ+N/oR/jOpcQN018RexQ7kmUWJoqdmi3TfXhKtx+df1fQvGeptEseiRawLkFYJKifDdIHBQecgPyvx2PCizgR2Qzz5HoBscWvlgAAvKNbHqXNnsOLbJ8FeLxWKZhg331NfkQnG/VUL+Ww6KJYBECpxAsX0HXe4JPx9BYryFI9oHsP02CFvsH/PHBuc3RccQi34+ZliQlKp4RaFfkYsSOa4sXqLqgCZWfO8TIHZP7H5LeeEIf97l83I0kWTIPRHiMEicCBEwt2vCTOlrwszhmth6X0IYGOaa1MK3/C3PnEaJtqUQLg4hscGRbV+a9a0lv7MQYdESDe5sW1tIDPlysSxMspAdkDBJeR+LQYWuFMzGi8shbR2VTEOkziVbr9dZ5S6/j3iBYvsLh3bZ/ukLNZTENYuQkiNoz/PuI+dzcT4KEPc4AfIqXradP/5L1bpqDRqB3D0xoWLrd3VPfvjhh8TuyYcffti/bjTxU8s3+bd/+7dJZYXlngixOxIn4iExy8ivNQkeaHdNuOmi4V0TJuprUtrWZglr+SXAsPINsBUcPBgAMAjhKr23x8+glrpO+67UNujhgZJtF4WilJLfgbx0cC0spivZytv3rkl3v+9NgW1ITlaRKcVJ8Jlr4hb7iCcPWdIyKbyr/+3c0od2pW24Vh/+ByqakFxDRnuOCRTeBw0WzfZ3JEK8eLdt7ZhiIZJSHgrJx5pPdC+FYvoqXlFfI15ntLonAJrdE1/wo+aa2PnU9zz55ptvUs09qXFG7okQDwaJE/FQyE7m+4Z07dIJvnZxaukG7y+ODNfqL7kmwLDUZqtrYgOBfV0TP5NK75mFcJlrEjVYBIYVuew5kRCJck7GEopLoMs1WSwWi/V6bYPHfkacq3R1g8+r1JWRhWu66F6XB7riAuHfz+8z2PY+MeGRVexC7qRwcny/vyEI7XL7T7//ehEylnNizx87ptg98XkprX2KfN+T0rkj+o7fv38/6Chv6717ws0Z6TP1961AiLknxi7uiZ2353RP9u0ar8pd4iEjcSIeArOdlKe4JqULT+Sa+G2iWblaIjzfRkRNyrjZYotrYre7OCbdZ8jul0K4gLzUcKk6F4d2AUMhEoVv+ZwT29a255lnDp/h0BpQ+eANNdpDLkquuwFmluiMvLdJwoX1NdmHOV/3mJ977P0NDq3iHCJQz5O0zTtZJlfRDRQCiK5BJ4AsP6l77YXtl8CwMh3vz16EcC5JFO6VUkolN5JLeUehmaUqXhbyVXNPai6Kd0+YyD3h7SL35OXLl6F74jvF2+3Tp09P4p4Au02CCfEYkDgRYoRImPhu8C2uSUTJNSklwtsMoLkmfBH2romt54t51HjRl+4shV5McU1Wq9UgqZYHPbaeB0BepHAoig9LAerhW7ytDfQshIsHcTYY5PvIw3Ssid51undIrt2AMwznos9mH/HgA+o5OJSwObTY2Odzj71/9Bjvgt3g3Tdm7MMAEbgoi8XCHrsy18RX6zKC/TVzCiMR0n84er7POYm6zJdyTGpVvKLH+Zar+pU6x3MVr5J7cnV1lfU98e6Jnfv4nNjinng+++yzo7knxozuiRAPAokTcekMTt7HCOmqdYMfa7r405/+dPC81vLBUe3+MdcEGJYQfvfu3cA18Ymro18Cyh2jxwYyNmjiXgtcnQsY9ijxgytgPHyr27af7WYR071XH+sP5JWXEiXDpzgJPkyGh6vQZW/From4TDaVvicgxw0kTFig+LCulOc1WVL8ggWzFyG8fwP1cC8gdhb5flS9y57nC1WUJhy8e8JOiV8XuSg1t9aaNPI6P+Fi9yP35PXr1/xZ+vPrhx9+GLon/v1P7Z5MzD/ROUY8CCROxCUz64k4mr06hGtiImWqa8Ls4ppEjRe9a2K0uia+v4F3TYC8s7Qf/IyFdo0NpmzGFxjmnPiKXPZ4iW5AuCzkmvQJzmk7A967Jt2gNKzQxaQTh21pmddRQd5Y0/JOsqaMyMO6uC/O1WazudpsNsv1er1cLBaLzWazWC6XtuNkTkqpaWjkFJZyTiKBX6re5XNMfDW+knvCXeJbXRQ75wBD94S/c3ZPfKhqyT2xCZ3WpozA8d2T3/zmN6rcJQQhcSIeFId2Tf785z8ndk1YmBzaNeFEeHvuIVwTGySUiHqa8LoohKtWMtjHw9t2Y2Eo3gnh1w8GZeBtWLCAmi5iW6Urc03c4NJyCbJcEyCu0GWDWD+4FZeH+y1D9yQFXeNB1btSSoOSwrbP2T6Ibf7JoGKXAfTHxkCElEoMA7mTUqre5ScMbH1U5CLKSwHaXBQmck/43GSTKFFJ4UtwT3zZeT/xVbv2qHqXeGxInIhL5eCuyVTGGi4Cw2pdp3JNuNGZf30bIJRck2hGlO/XYtF5PQ+KWHh4oeGTdu15wSAtm0m2meKob4SxWq2yJHhQrkm3RGE5ln9SzDUhRTL6e4rLJG0dFf7NB87JxvU92Ww21+v1moXuQOD6fZyFincBfaEHDv/yXeFLQsQLGJ8PxmKlNPHgc8/Gzhkt7gmfn+zc9e7du5O4Jzax1OqeeIFSKjvP/OIXv5jjhKGTjrh4JE7Eg2Fu18TPbI25JsyYa+KbLh7bNbG/S65JqQP82CyoD/3oPicAVOPa/eApckp4W59z4sO7bNDGM8s1NpvNYnE/2hvMeNuA0oRKojyTbukb8aFSoSs1hA1puYwFhb4naRvat0gpLReLBfc94eIK126d9TvJmjImh3cALXQrpfESw6VjqST+OQzT90CJjnfLO4n6nEROia0rFeDwzq5NsACncU9qneIZfy1gxtwTAPjtb38bPrd2/VJol3hoSJyIS+QkrkkpCR7AaOlg4DCuCXBfRhOY1zWxxWY4eRs/81kanPjY9ShMBLh3TaLqXKXZXhto8X12Rew9eOBmAoFDutwgcLler7Nwrs2wp8kgXwBUCpbCZexj+AGteEDw78oCAuSerLuu8djuNyxwB8nxoP2p22/78C6/nzsB0h8btRLDvndJqWJXvwMjDvUaq9oVuSMl96SUDH93d5ceo3vy7//+76kkUCagE464aCROxIPg0K6Jn/GquSbAsOni3K7Jy5cvAeSCJHJNvEjZ1TVp6WlQCuEqNVpkEQLEDRV9nDzH0Uc5J6WQlxqca4KgDGwKelSkYZ5Jlmti41RV6LpMUt01AVDue2ICBVT5Dd3+5EO84AorpHu3JSsr7Pdfe28THxy6aJRyTko5Wt49scd8qJd3T6KqXVHeCd+P1kXNXoFt7yW7PYV7wpNILe7JX//617SveyLEY0fiRFw8+1jara5JbcZrLAne3wf2d03slpuPGb6ZmVW+Aaa7JvaYH1hEFbuAuFFbKbkWiF0TP3DimVueDebqRVEiPM8o+9AuG/wtFved4EEN9Dbb5oq+/Gsf2mWuSfc8K0ecuSaAQrkudakRbdvd2j7A/U6yqm+2X6ETu90+lbkn665anIlmX1bY8MJ+sVj0AiPKOfHVu8aKTiT6Ivj97FjmdVxS3IsV755ELkqpjDC7J3ZeO4Z78sknn2R/T3FPjFJy/D7uicoKi8eCxIm4NCafcOd2TZiaa2IcwzXxgsS7JsD2Qg+0uya15FUgr84TlR+tuSY8UOoGV+FAyZcFtuf7QZgvqWpwxaNum763SSdMsiTmLgegHzgm6ldhycvdsqDXyhYarIoHTLf/AcPfvxcpyeWewLlxm83m2vY5bEXyIOekFNrF+7gdC/ah+Fiy5wPjvU/sWLT7Jkp8B3kA2bqolHhrta4x98Tgc9uh3BM7P09xT6aUFm51T6aEdxUm6XQOEheJxIm4aA7tmvzqV78azHTZTFhL6WB/H6i7Jm/evAk/R+SaALlAiQSJd02A7cWft4tcExtsRIOLqM8JMAzxilyTSKTw4xxiEvVq6EeDbrbYsHVA3g+CQR6O5UNvrrDt4j3obeJzTZAPIsOZ9zRh1r62HIq5Pt9jWgrfX7Z/meglUZuFC6Zt35Os0ALu81WysEHax/p9u3vvQaK835ZztFIa730CYFC9K0qIt9fidWPuSSkHpVS1C9g2YowmYfZ1T2wiCMg7x091TyL2dU+AoUBRWWHxGJA4ERdLizDZ1zWZir9IcX38yDX5+OOPM9eEb8dckygRHshFioVAsGtilMp4+lnNaEABxK4JP249TMYS4kvJuSkNywIDwwZ0tq3NDntBwiFduHdLErpwGa7QRaE1NpPdC5MuQb53TbCdFR+4Jt1XkkoD2X04xkBbtEHfXf+bA4O8I85nyqq/Abher9dWtSsTvonCuuxYKcFFHnz+Vfc5s2PHV+wC4kkCnwtWSoj366K8s1q1ruh8Y8v79+8HEynPnj3b2z0xxwQAPvjgAwBb95rdk08++WTUPRlLji/lnxwi90TuiXgoSJyIS2LSSbYmTOZwTZiSa2KUusEz7JrYBRMYd00sET5yTeyC7V0T+9uHUvhqOq1Vd4B6o8VaaJc9p1Sdyw+a2BlhkeIHcNwXgh8DNV3kCl3oBofr9TrrSWGz2ovFYtmJlIFAsc+owf7jhH932gWzpp62H9lCOUzX3T7H5avNObFKcJlQ4RBGSowfHBfRsVTLQ2EhE/U+KSXER+4JkAuWlt5JUYipd0/8JMsu7olh7gmLFXZPPJF70orcEyHakTgRooNnrlryTMaaLvquwp999lnRNTGXxFwTu2ju4prYTKK5JldXV4MLus1IRkmoRq26DjBepasltCtyTYByDgo7I/z42ACtG4Atum36viSpwTVJ3aw2tr1N+iRlqK/Jo1/cbz6o3NXtK5l7kiikC3kIYeaeoBMmqcO7gnbMuLDGzBHxLqTP0yo5KdGEATug/P5T3JMWF4V7nnA4lwmVud0Tw5+Pd3FPmKnuSY3W/BO5J+IhIHEiLoXs5Lpv6WBgGNLliVyT0kXGlw5meLbNqFXnGnNNuEKXuSa+0WJUjWuqazIWJ+5DvK6vr0ddEy9SSg3gStsY/Dgnx/tSwhSL3/eNQJBrgi7fJG37T/jKXFyda5AMb4NUP2gVDx//m3e3JlBYmPRFF8hFyap3paBcNRVtKDVmzApCeEfEFhfeOOgV5I/Bq6sr+MeAYYd47554J7WlOzzf1iZNzDmZyz15/fp1PxFUyvfzjLknL1++LB78Y+5JFNpl7olH7ol4yEiciEdHFNLV6poYY00Xx1wTYDhL9/3336cPPvggDDUYq9BlF2d2TXhmkfsFWJI8h1BM7QQfDTxWq1U/gOFqXFblx4d2cWgJD3Z4wOXDT+x5/Dg9BzzY8iFdNrijWxMbfZjNxnWDt4pdINcEJEpsltzGfOpr8nixyl22bwDDyl0gIWwhgy6E0Pa3rCGjLU5oZyKD8Y4Iu45AHlJZKjvMEwJjCfEsXuz1S2XGgTYX5RjuCfPdd9+lN2/e7OyelJB7IsR0JE7EJTDppDp1RimardrFNYkYc01q8c3A/UwfX0x9X5MW16TU1wTIk09bq+pEIRvmmkwJ7WJHBBjml/iZ3GgQxWWDS6VWQbPNKLgmoKaLoP4myVVQwv2AcVChy0hnEGak5TQL061L6f4BE8TWE6evDJdceFfq9rcuzMv2Uet90neMj/KrgGFzRh/2ZQK+ltNlx6Xdt8fY+ZzqnvjzBvc7ic45ln8SnbPmcE9ssueHH35I7J60UqvcBZTdk1/84hdHc0/2qWQpxKmROBHnzuDkO0f54FJIV2kWi4XJWPlgb/XXXBOu1FVyTYzr6+u9XBPLPRlzTUrruNEaUHZNWkK7Sq5JlIPiw09YfPgcExuY2WOUG9K7Jr5C14aaLoLCuZIL6eoS4Red+PKz44BmJh81tg/QvpC5J+k+VykK7RqEd9F+uVx0IHBP/D5vx50/JnzoY61alwkbYHs82mO7uCdRojxQd2sNDj1tdU9YpAD5uZLPoeyeWO8T75609j2Jwrt+9rOf9fen9j2pMaX3SYDOUeIikDgRD4o54nBLFboiItfERMoU14TzTOxC6V0T4H4G8Pnz5wBy18TPFBpjronNUE5xS3Z1TViklKpyRTkoPnHXBkpR2WB2T/ix7n36Cl1pO3u97Gaps+Z46NwT5Lkmg7j/7rNHX+9epMKM/KFJezoG4h77XmjXtCIKfed4UFnhbv/LQryw7Rh/xZW7VqtVliBvx4s/FvzjvmhElGPCxySLEmC6ewKUJzKiHBTvovC5yX+/NfckOic+f/48c5y9e8K3TGvfE4Pdk7/97W+T3BMWKHJPxGNH4kScMwd3TXyuyVg4F8+AsXW/r2sCDC+SdvEE8hk/u8hGguTq6iq9e/cuWaWuyDUBtjOSTItbYvdtYGGDi5pr4kUKz+zagMie690UP7DiHBJKds+qJdljm81m0a23yee+QhcN9gZx/3AJ8olCurr3S3AVuuD6muy7MHO+7iGExjE/3yUs3f7R769AnnuCbR+TLN8JlBSfnHuSqHKXVe9ikWLwscBJ8CzwTXSYE1nK7/Jupr0+H/u0Dwzck1oIKN8CcbUuT6t7YrBQYWHC51K+z+5JdFtzT4A4OX6KewK0OyhTSgsH10zNKIizR+JEnCuTT6CHrl7ScnGZ0zWxW06GZ9fEnmOChMO6os7wvteJd01a3BJbFzVg5FlVTojvPmPmmkSlg6McFB+SYuts4BclA9sg0P9Ncf99zD/uhYivltR37Qa5JsHr7jWoFw8XJ1h4n+zdExIfg9AuUP5JotwTrjbXHQMLPiY8viiELyJhgqOUB+bdk0iURO5Ja9Wukotii3dP7BxmePfEJmx82CsQuyd2308MceWumnti8OSUd09YoBhz554I8dCQOBEXwyFzTSJqSfBTXZOnT5+OuiacmMmuiV1E+eJqF2GfDO+dFOtnUgvvAtrcErv1gwpbPyW0i8NIeIBkYoRnYoFtNS4fwuLDvHi214mSrELXYrHIkpIX2z4T4aDQng/1NdFSWQzf94QclKwgQ9oWZRj01bFwLxPJXLnLRIm9Ph8X9v4cxpVSXlQiqo5nx405KfYc3saO9yiky7aPjv9S1S6+789FvhkjsBUj5gR794TPf/4c2eKeGK3uybNnzyaJBZ7gaqneVesaL/dEPGQkTsQ5chTXZCykixkrHcwzZl9//XWqdYIvuSaGXSy9a2KPjyXD7+uajM1wRq5JFNplgxEf2lVKgufBkBcqnMhrA65arD0D55qk+47dV5vNpu/MvV6vs2RkbGe2o1KuyQai0cBUPF4isdLdt32xFyg+Ob67vbZ9EZ17l7rQwhS4J91xEbonNSEfhW/RZywWrABi98SHdJXck+h8Ep1v7PxkEyuRe+I7x1soay0pnid4fD6fnyA6tHsClPue1MK7dnVPJFDEJSFxIi6CmmsyJkx2dU1Kj3ESfK3OfeSafPjhh/0snFXkKpWz5IunD0mIEj9rrkn0+Xy1LqDslhg8eOCZ0Ci0K8o/iQZD5qbY6/Pgyl5nQQ3kokR43h6diFiv171r0sXp+27wVrL1OqWUlQ+mASGH4vTCxBabqRbC0+2jALLGjAu3T2XNPxOVF14UusZb7hS7J16McK6JHTNc+Y7X+Q7yKQ37DPF6Exz2dy0hHsjPGV6s8P3IRfHuid2Wzm1+siYqKWyhsSxM5nJPSi46sM0/aXFPgK1Amcs9KaDzlzhLJE7Eo6AmTMbKB7eUDi65JqVZthLsmtg6dkoi18T+rrkmXELYZiX5fW9ubgbhWtGMZvcZAcSzo6XQLhYPHMfuB0y2jrfjgVOU5AtsG8nZ+9DrLVJKi/V6baWAlzYbDYrvx7BDN3f0XoAKL2FbIhaAwrm0DBcm3a9IBrbuSdY1PlX2yW6fXW42G+t5krl5Pjmec01Kx4z9XUuEt228CCmFdJXck5LbOpaDwk0Y2UkZc0/4/GhCpaUh467uSRTe1VK5CxjvGh8xc+6JBIo4OyROxLkxOFHO4Zp4/GxUywUBqDdcBLYVXPzs2j6uCTBeQtiX22xxTUyoWBJqKRacq3NF1Xd8aBc3cYuSZ4E8AbcbsMG7IbadPZcHXl7U0HM4Fn/RfS9WqWu52WyuFouFVUfKqiRhmwRvzko/AMRWoNj/Av5bCIZESiZikeedZF3jrd8O7Yv90u2zfd8TYJh7YkJicFCkYWK8iQkO+bK/uYkjEDdE9eXAOacsclZLeWp8y/drPU+49wmHe5kwWS6XKcrHA7YO9NzuCQB8/vnnAM7bPVFpYXEpSJyIs2aOk+lU16SWCG+U4osZnl0b6wQPjLsmPhk+CuPa1TUxSjHhPJDwpYRtvU9+B7YihMWGn7GNKgl5oRJV8bLbqGoXgMVyuUxWMjjluSZhN3hsZ6+5dHDmmrjywUKM0gkV23fYSVl0bp65KH3eCVwVOdpv+9yT5NwTAIuWxHi/HoiPS2DrXnqHxRe2GAvpqlX4KzkmkXti57Fo0uXdu3eD9b6SYZS7N+aecEPcmnsSXQeeP38+cE+i/JOae1Jy9tk92bMxIyD3RJwZEifiYmlxTabkmUSU+poAw5kxs/Yj14Rv93VNbL13TXjmkGcUo7ht75rU4sFrYsXPhvpu8Dyo8X9HTRZ5BpiFCs8I8wDMx9DTfe96LNM2x2RQPjjlIV1X7rmWb9KH7NBAU4uW6mJ09/sQL3TOiYUbpnw/7B0UW2zf7RyUBToBbu4JC4xElApH8HHZfZ5itS52OnlCwYuSWkJ8rbBG5Ji0do6vuSf8nCgpHojdk6ghY+SefPLJJ1X3pEare2LU3BPPju6JBIo4GyROxDmRnRwPbUHbjJQP6Wq5UBhTXROOYbaeJsA8rkmpQ7yvemNiBBgOBmpCBCg3VuO8El8y2M+01posAgidkEioRCEs3XZ9DwhLhHcVuNglySojYTsjvbTXsc8FlxAvRCO2CyVsz3G92wFy6iy0C7lr0ifF+8T4Lv8k8evZcRAdK0BeqavW98RXzLP1Jl74by9KSsUyaiXJS46JnbO8e2LvYULFN2M0oWLuif0YLe4JcH9+HnNPPF999VUygWJckHsixNkgcSIukpaqJCXXZMoMlOH7muzqmtitb/pF71N1Tewiu49rYvBFvpR3UooV59hyGrwPSgbzDG1UutQLFT+Q4uRdFiAmYPiWQdcJHtvwLO5r0sf0g/qadI9z00Wu0BWKkjRhBv0hLXNy6v/lWN8RPZa6x+34yZqDwgnnlDspfcGGLmRxkHvCyfGRwxit5wR3+zuq1mUfnI9VIO4a31pEg2+B2DGpdY4HgLu7u8HkjD9fAsdxTwyeuPriiy/Czz3FPfnVr34l90Q8GiROxFmyr2vyi1/8onqSLc1EvXnzpn/eWEf4U7gm/jFgN9fEh3ON5ZoA2/4GpbySqHpP9De7LF6olJLdAQyqDKUAdAM1KrfKnbivgyUb8IFi+e31bCCJ7YU7lQagj4VDDuIfCu5/zNw3WjgxnvuecC6UFyhWcW65WCx6YYIu58Tjxf6YmzJWrcvEC29TKnwBTM87iRwT7hof5dCNuSfebeZJnzncEz7nR+7J3//+9yb3hK8/wEkqdwESKOIMkDgR58JRToi7uCZ8Eam5JmPs45r40IR9XZNoVtK7Jjx44MEGx5mnlHqR4ksG2yClNKiJusHzwMkPgIxufeSW9ALFEuGxTYbPGt0hj+m3gZ6F1izp9foB3EMfTIvDwvuP32etIeNiscjyT+CENPXo8a5gVrXLjqlO0PcOJx9rnG/SfYbsGCxV1vOTDPT/hSLFKnvtk3fC90vnNcszsfOhCRU7H9ZKCgPT3ZMnT55kLrl3Tz7//PPJ7kkLqtwlHgMSJ+Li2LV8sMGuCc9M/fKXvwy3r9Wo5xkyb/Hbxeu7775L+7om/jG7ALe6JlEIV8lBGQvH8HklPv8kGqTYICZyREpCxZ7rhQqwrebFIV3rrumigW2OSS9I/NINAG0bG+RxEnxWoYvcGy1amhe37/SiAdSYEeT0oSvgkFwIoi2cf4KuVLYVgbDXN7hHkB1L3jXhY60WyhU5LFFoJz/uzxMteSfeMfENYyNXmM9/UeWuOdwTPo97vHviH5/DPWnJPZkJzcKIkyJxIs6B7ES474zOrrkm//Vf/9U/brNZ/uJhrkl08WlpuLhrrglvyxfZVtcEqMdyA/UqXbY+6nUAxOEdpUTaUrlg246Fir2Xe/3kAZCWy2WyJOEuUXi5XC4HVZCwnYW+9jPR6T7XhF2YftzlB5tCtOL3ne42uX0ty4/i4g2Iq8stzXFZr9fLrvhD8fjwRSgMFhPc94SFjW0bFbawiYxIlPi/gWl5J3a/JFaO4Z4A2wklm2gquSdPnz4duCdM5J787Gc/m9U98cg9EZeIxIm4KI7pmnhh4gUJ2/be2veuiV3M9qnQVapCY3/bBbrUG4Av8JFrEuWb2IBhbDbUJ8ay2PCDGqNFqNh7+7h5m3mm7fuZY++aALhar9eD2Wce5CHuG8Hv0c98C7ErvtcJOSimxvvk+BSEdjlB3edJWY5Vonwpfo/NZpN1ifdOJAsSW8/rasny1jHexIYXLaUJDaCed3J3d5eiMsI8yXJo9+TVq1fFCaVW+LoRuScRx8w9kUAR54jEiTg1sw74aq5JyRIHYtcEyC8g+7omxlyuCa+zi3TpPcf6B5TyTVarVS8WAAwGGSw6uKRoJEqixoncIK4kVHhWF3FDxF6gsGuStiWEs54RKYV9TTiki4VJ9j2mMwgR0nK5S7AvpXT/QEpbcZxV7Uqx83e92Wysb8/S9nuQsE4pD+/iCl0sVLrtB5MHto6T6DlZ/urqCiZS7HzAOWYsWnwoaEpblzXKO7HzE0+gRMnxwLB/0xzuycuXLwHk5+qSe/Lxxx9nv+tnn30GYHudmNs9GesaH5UUHpvUKwgUTcaIkyFxIs6K2izOvq4JM9U14Vr1wDDZkbGLlb+IcbWXV69eATiNa+IdlLF8Ez+Y8IMOdk14xpUHLTaw8ULFBlC1TtYAsvV+8IXANcG2olFYlhXU1wS5MMnECahHhR9cCjEVty8lt/A+OOh7stls+v2XijsM3BM7FkyY8HFj9+2Y8zlgNnFgH5KPZT5uuSgG9zHyxztPYvgqf8Cwb1IUSloLR+WQr9au8S3uCYDQPYn45ptv0scff9y75v/85z8H23r3xATKubgnQpwbEifilJzENfEn+RbXhPEzYRZn7C9SET5E4JCuiU8ird0v5ZvwiLzUDT5yTTjcI0pu5xlYHjyVBk0888uzwSDXBIWY/fV6fZ1SyhraYRsWw40XFyBnJgWz3ULMhe1bvC8jFyhXbhmUFY6qd8G5J/64GpsEGAvl4nW1ZqtAHv7J/ZHs+PYTIXzfF+qIJlb8ee/Q7olNMPkiJ54x9yRiTvckQu6JuCQkTsTZcCzXhPGzUxE86+XdErsIFV77pK4Jhz/4xHjf86TW38QGIvY355/YgKTkmtjzWWD4dVxNqBRuws9BXkEr62uCwDUhEeL7m4y6JvQVnDwkSMvDWWzfSmlYuQuB0E6uclcaCpR+X/aVu1ar1YInAEw8lMIna6Fcfh3nnHlRwtvZOaLVPbHzFBAnykfnMzvv+UaNY+6JNWTcxT2x8/pDcU+UfyLOBYkT8SDY1TVhuEJXlGvC2IXGLkL+4sRixHNI18RXr7GLOc80rlar1OqaeFFiAwdgm3/i48/ZNUndSMyXHfWzsAxvPxg9BWAbymLVi6JwrizfBFv3ZJBEbJ+BBpJCzI4TLLbfJdsnu8UESlgKG+QAWuUuE+v+OGGBUislzMenD+Xy6zixPhIvPsQrck/s+/ANGqPJE55w4XNalDjf6p6wYzLVPan9vqd0T6K8kz3QSVAcHYkTcSqyE94pXJO//OUvYTgX410TvsDUXBPGLmY//PBDOrRrwpVrbOBQa75Yck1KZT9r3d+j8qK+ZKmt4zyWWtUuHkD5WPjVatW7JpvNxmLu+4aLPMPchXZdpeFM8xLb2WrvyoR9TXYhTZhVfwjLrpz6cx/zu6n1PYFzAS18C+QAWj5Klxi/7JZF6poymoOSCGCY+G5Y2Fd0bJbW2ef36/k8ELknpXMM55uUJlAi9wRA5p6YADEi96T7TDu5Jx988AF/nqJ74q8R3LD3FO7J2LUUkHsizgOJE3Hx7Oqa/OIXvxg8p+SaRKFdbN1zxRaeWeOLGHBc1wTY9j9h14SFjHdNSv1NfClhG5B4h6PmkPjypLbOCZj+MS9GOJm3e51EA7C+BCuogZ3PN9lsNteLbRduLr/aDw5tABkNKP36qQPSx8K+A/eHTPQ/d7cmIHqBstls+spz6IRJt29nTiA3ZdxsNgtbSHgsvPAHtseYD6mMjtnScVzathTi5c8x/QEHZKXLS6GnfD7bxT3h9bZdq3tik0vff/990T3x1buAuMKjhxszHjL3ZEcex8EpzgaJE3EKZnNNfvGLX8zqmrAwqfU14Rkx34gr4lSuCTDefJGrdHEfAq7gZdvyIMP+ZqHhQ7lKM662rS8vXEqG5+peNtjCtidJXzY4UZIw8vwSG8gtaRCXJcJjK05SSuprIg6P9T3BsEJcL7i7JSwnDGTlse0YMDHTV+9iYeKPJT7+gLLbGa0bC/GKXNdaXlupUhewFS68rjQhw+7J06dPYbe8ns+rQN094YaMY+4J305xT2rs4p6Uro0t7okQp0biRDxIdnVNmFpfkyjhEQA+/PBDAFvXxGbYOCSg5prwBREYd01KnZKBrWtSqnrjhUfJNbH8E9+/wM+Y+lhyL1x4IOOFSi0ZnpN0g9ngPt8ErvQqXGWj7n7UdNF/3J50BmFAWh7mUtjPUrp/MGHr6kWJ8b17gm2T0T5cMXXiJnJP+JgC6qGUrnx3MXestt6XHq+da0yAROeqaJ0vAGKvZYKEz5ktJYX9/RcvXmTnau+efPDBB717Yud+YNw9GWvMGLknUcl74DDuiSp3iVMjcSKOzcFdk7GT9L6uCcOuyYcffohvv/12sA0nU/IMnJ+xs/VTXBOuyhWFN5RmHr1z4l0TW+9dE54J9YMWG4iklId6sEMSVQPimdyoklCrawI3u5youpF11vaVjeC6wUN9TcSRIJFiO1rm3mG7f/r8k2sriZ0C8c3OoFWx87knfEwtXAPUqAdR93mroVyl9Vy5r+Se2ARI5KrUqnYxPDHz/v373j15//592tU9YWESuSeMnftr7smUxoweLnkPyD0RDxuJE/EgOaRrwn1NoveuuSbA/QXvxYsXAPLZOrtAWhWZkmtijkjklnBZzVrMNq8HhjOWkSixv33oVkppIEpscOP7HpTECJAPjO7HVJkm6QdLJlCSC30h8XGdunwTIO8In8g1SZRrQook+kkFkfZwC3gRW/g76fZF2y/D0K6U4sai3f0+ZNHnnvBxB+ThWtExaccir+eQLT4PePeE10fd4mvuSZRjUjqHjbkndntK96SltLDdl3sihMSJOC7NrskYNdeEhYlnTtfE8K4JxyLzbBvft4udn6nji2XJNTG4A7xdpIG4+WJp1pEv+iml5EWKDTJsWx50lMSHH5h4McKx7VH8u83W+hj4zWaz6GY8FzYjDDdwA+WYYFg62Idz9a4JV+iC+pocRVSc+v84lwWIK3el+wcTnHsCyqHi/dzEud0H9T1B1zE+Sozn48w+AzshdixGIZl8zLe4J9wt3s4xY+7J2HmsloNiDsoh3BO+b3j3xJx1YLy08AW5JxIo4uBInIizZC7b+ZCuCZeNtIuSzaCZawLcz7RZxRd2TUrJ8EC9Rr9vqmj45opTXBM/YLDX9CLFixIbcNgAxW/jByuRGAGGVYPgXBPvmHBfE264iEo/iG6xXijFCl1CHBMvVLrbXpigq9qFrTDp93VzB7swLxMsV6DKdXzM+GOvdKwFye5Z/peJDp97VnJV/DnD3BMgdmvNPZlStYvdk0iQAOWSwlPck5cvX2ZOeM09YaLk+FJjRsNfm4CzcE+EODgSJ+JYnNw1KXWD38c18ZRcE7uw+RABnwzvw7jev38/WGfr2TWx9VFPk5prwhd83wStH7GjLEqixPjSzKoXMPycCE7GtYEVusGa9TTpygJfbTYbKxvsQ1yyPJO0bW5nnyXRR8wqdKUdZsG1PL5lLqxyV7p/Ud4vUwpCGJG7hX0oo4l129ack0V3UNuxxK4IOze+pDDngEXFKvgYLyXI2/Yl98Sfd6ZW7drFPQGGk0A198QmlUpOip37v/322/Thhx+G7okx1piRr0k+tOtM3BMhDorEiTgGJzkBtnaDZ3ZxTXzH4O+//z69fv0awNA1sdcqJcMD01wTuyhHcdi+yg3PNvKF389g2mDCXjelWJT4xHhfocevB4aVgaJO1TxoYvFC8fOL9XpdTISHq9JlAgZB08WO/vs8xKBTPGwOIXScSMlCGP2+zgs9ZiFey/V6Peh9wschuyd87JWOUT4mI/eE1/tmrHweWSwWA/eEE+d5fUvVrlb3BNgKFv4dS+5J1JCR3ZPXr19X+54AwCeffAJgvLRwxJm6JzpBioMicSIOzeAkNuaa1GZzan1NdnFNmDldE7tYcdlgc01KyfBekES1+p88eZK5JrXEeCNyTqKuzLadDSS4b4Gf8ew+82CGtZQoWxvoRKVMa64JXPdsP1BjYQJyTpIrHYygQlfrby3ukZibHd4Xe/cEQe6JCREvVmidifHePeleIyvJzcelD+MC8vMBH+/2mJ+M8OtLIV7ANs/EuyeRqzLmBLe6Jz5hfsw9sdfkczdwf24H8hDeknvy9ddfNx0gpa7xp3ZPFN4ljo3EiTgkRxux+JkiPln7WSZ2TaJu8BG7uib2/Gj2zS5+lmcClCt02Wwgr7eLcZQYP5ZvQp8rq44TDRxYlJTKBY+VGLUmbz5mnYWIDXoiscKuCbp4+s1mc7VYLDKBYrebzaYXJ2kbex8JlMHAOk2c7X7Mi763+b9H3ifT/Z1emLjcEwtpHFTtsuR4c0+wDWnMhIkdb5xPYu/L2DEdPVZLkOcywpFIKZUqtzw4Ow+1Vu2a2z2J+k/5PlVA7p5wqBfnn5h7Atwnx0+Z+Dq1eyLEsZE4EYdi9hPjLq7JL3/5y8EsExCf7I2vvvoqlWKBa9jFKXJNgHIyvAmSfVwTIK5e42cZOSwipbwyTi3kIhIlfhAC5E3YeFsWMFElIBYti8WiFzLsmvgKXYka08ENztA5JlReuC8d3A2IihW6hDg2Tqj0x5dV7rJ9Nm3FNZfOHlTtSs49Wa/XS2yPgUFiPB+X9L6DIhY+hMs+Z0pxAQxbzyFbdo7w5wz720+WmIDhc9ku7gmwFSSt7gmQJ8UD8aQTT0oZvnKXuSdRWeGWrvFn6J7oZCkOhsSJOCr7hHSVKLkm0czSX//612TChF2T58+fD97XZrZaXBMO6QLGXRMAmWtieSUl18TP/EWuia/SFeWbAMOLPM9GRsmqY6KEw7lKs6h+1tQeW7iu8BG+Qle6b7yYDcr8fRucdfkmJmgGuSYPXZCkhln6XV7jmMtjxH0HvXvSLcv7Q2fB+SelSnVZ5a4uVyttNpvFarXi7vGDCQJ7zB/P/liNqnX1BxjysFCfV5JSGm3QCGxDvfZxT/xkT6mksP19e3ubuSdAnnNi963nCbCdmHrz5k2/bh/3hK9Rh3ZPFN4lzgmJE3EIzsI1AYazS9EJnmepvGvikxc9vnSwWfotrsnt7S28GCm5Jhwz7fuZAOXZw+gCzzOSPDCwGUtzSTiUC6j3MCmVC7Z1dhsRhZTg3tkIK3SBYu4RVCwCOSe0bTYQY9eEKhU9uCVijtc4Jqf+Dk/xm/m+Jy7UMazaZQ1IQQ4KtsdHn3eS6FhIKQ1ywtjRLLmdJbFS6ntUKqjBeSmlBo0pxYJlX/ckmgjidXz/+fPn2TmcC51wzom5J+aa7OqeAHHfkxcvXhzMPRHinJA4EXNTPPEdYtZlimvCJ3aekeLuvCZMbEbLLiIl1wTYJkGaWxK5JlEJYbvvQwpMkCwWi6JrYjOCkWtSml0E8gu6vYdt552TUqKrH6zY6/DgJto2qszFAyCDB2JRhS5sQ1qyHg92P7lcE1QqdPlBoRCnxu+T3f3ePWGB0u3jV3wMwPU98SIdndDfFLrHj/U28ce/FyPmoPL5IarW5V3aWoNGFixT3RO73cc9Gave9erVq0FY7z7uSdQxvsQu7slvf/vb8Dk7uCc6cYqDIHEizobSibF0IgVi18RO1jyr5GecDO+a8GPsmnz88cfFz2AXI7P3I9fE7nvXxCfDRw3C2DUZq8xVck2iOO6Sa8KNFUtCIxqMeDfFbn3CbQkSL8lCTrDt4h5V6BrE22NbQtWXDjZFkkAChfuaHIM0cRZdy3xuxKVR6nvShTeGuVdp2DW+r97FyfGbzWaxXC7tOOhfOzpOaxX2IrFi2/F6fn5KcUnhsRLDXrAA4+4JnyftvgmSXd0T+/tU7skcuSf//u//nmrX1TEU3iUOjcSJmJODuCb//u//Hr5urUJXDZuJ+uKLL5pdE76dmmtSc03evn07cE2ihE0O7+IZwVbXxFfAAfKGZ5FrAgzDMrwoAeqx5rZt5J5w0m0kXCisi8uhZuFcboaYRUovTJKr0MWDVQ2SHwfH/p3n3l8SiZQOFii9MCHnMHMR2T0hcZO5Jr63CR+fTCRWggp8o+eGlOLKgPx3qR+TPVZzT+zWuyc2ATTFPQHGe5+we2KU3BNmzD354osvjpp7sgM6sYnZkTgRB2cfYVKa3Sl1gx9zTUrCpNU14QvMBx980JRrYvdLroklw/uwLhYhQDwLONU18c3O7PGU0sA14YHEarUaDDzstUqzpv0oyvVMAPJkeB7UBM5Klm/SDcCyMBYbjKXtzDHnpWQVugD1NREXhe2rJlZS6opDJNc1Hq5yXdoKds5J4dDIBS0sfLL7fB6w2zGxwv2OSkUy+LVMeIyVGI7yTiL3JMo74fssSFrcEzsHt7ondj0ouSfWNb7FPYmY4p7UcjKj6+uOXeN1LhWzInEi5iI8ObUKk9IJseSaeP74xz+mSJh8+eWXg229Vc5J8F999VX67LPPwosGsL3IcCfgWl+TFtfE/i6FdQHb0C6uQuNnCPdxTbrPHIoMv761ihdw745EfUsM/9yUtnkm2M7uLtb3Xa773g48CANwvV6vsyRg5E0Xq31NbJ0WLeeyBPsnF3Gw26xABLZhjn1o12Kx6I8T6wlkxwYlyGdY2JYdv1ElPXvMH7spDcVIqbw4vxYLHn+Osu3tHBUlynNFwshF4XOn5fLx9zvmnhil3iet7kmJQ7onhndP7Nq6a3iXQrvEIZE4EQdj35NXq2tSC+f6n//5n4FrAtST4Bmb4frmm29SyTWp9TWx+1NcE5up42T4aPYPGO9tYjOLra4JkIdyAQCvN1EShX5FeSfmjkTuCYuWYDY2pTzpd1lquAhk/R2s1HDW0wGVviYpGAwKcUrcvpmJ6k4UcOWtBZww4WMD1JRxsVj0eSpcottCKJ1I6I/NkuPJ4iE6H/D5ppa3FokSPk/ZuWfOql2t7omdq1mo2Lndqne1uifcNf5c3JMIuSfi1EiciDk4+UmpNQneuyb+IsCuCVdVYY7pmvBMX+SaeAeFRQjPLE51TYDcIeFQrlIVLx9bzg0Wo7KkuA+36rfvtsvKB1Nvk75UqrkkIGFCS98NHiRM8MDESApm22vLKd7zHJaHQvf/9PsxyD2xrvGp6/+TnDDhv6lxY1bFLhXwfYi4lHCpR1HkvPo+R3wO8Q4Li5KoQWPNPeFzor2GiRR2Uaa4J/5c7Xuf2LnfCqKcs3viOYB78nAOOnFSJE7EQZjimkSzNL/97W/DkK5SronHh3P97W9/67vusmtiRBcFq6pironNgHES/KFcE/vbaK3S5WOwvWtiAwR7zC78XqSwGOHOzq1VvHjwEs20ctgIXGQIlw9OVA44kQgBJfxaXL3vBk+hYYkHqw+hr8lUTvGe58Cpf6e5v/dEIgXbXkC2v/dhje7YyAQ8uyf03KysMIsQnyif0v0xzZMPUZW+7nOCzy8c4lVqxsjb2d9Rg8Yx98RP3NjjNffEzrl2bvZJ8T7My/c+8fvfubkntcR4L1B2dE+EmAWJE7EvgxPYMWNROdekRCmcq+aa2EUDyJPguelii2tiM2xTXZMoPjoK4bKeJ9454Qu5lQoG8oTTSJDYOu+a8EADiEO5/Hp7Dlf9sW1YsPicFHQJ8Ov1uhcmNvBKblYYVEI45UKmd014MFca9AlxrnT7qh1O7J74nicm5sOO8WlbTKJ3TrpjbLGwgzwNQyx9SCYdp5l7wpW7vIvqu8PzuYXPQ16U+PMScC9ELJfOu8CRYxKdL0vuCXDvVvswL2BbVtjO6SxU2D35/vvv0yW6J7si90QcAokTcVKmJsK3dIP/8ssvs1wTYBjO9dOf/rS/b0nwETbD1eKaWNxxFMo11TVhnjx5glKZzLu7u9Sab8IXfSC+8Ns6Dp0Ahg6JrSuVCSV3JNUAiQdXPah3TQqipO91Yo+nQq6J/dspHb+vyVywqNIyjwtxidC+zMdOX7WrOwb6/JNE7gkw6B7fuyfuuMuOTQ+wnXDwEwvsnvCkhQ/xApA1XyydhyI3ZaxqV61YiDWjbXVPgHsR8vbt26wnlZ3Xo87x/jfbxz3h61SJKV3j5Z6IS0HiROzDQVyTWiI8/93imgBbYcKuyf/7f/9v8Nm9a+LDuewiU3JN7L53TVhw1FwTX0I4mgXk+7zOuyb2993dXXYRjy76ts4GHpxXUisHOtZ4zWZV7TF/6zrB9wMtKhvc55vYYiFcGDonvhu8DdqwyRPh7X++qEXMw6l/x31+f66OZQ0aQfs68hLaUXPSLLyr226xXq+th9Ag98TCtux9fYhm997ZcR01cLQP6/skcfNFXl8TKiZE2D2x+zc3N0XHhO+PuSfAsKQwcO+M87ndlxUG5nFPDL5OldyTCLkn4tKROBEnY+qsTGuuSalCl1FzTUpJ8Mzr168nuSYAmlwTvkjazF408+dnBk3E1PJN7AJvj9nfNmgAhiWC2TUZa7LIAxGOV7fHC+VIe3eF80w2m81isVgszBGhUBRfhWjQ1wR5Ery9vd3RYF9cJH7f7W55Hy8JFC9S+qR4quCVOSddrtbA+awd13x8cynxUj4KlyVPaRj2FYWa2jYsSvz5rnaunOKeRCWF+XwOHNY94dAuuSfiMSJxInblIK4JEM/iRCdTnh3yJ2MjCufi2SgTJnZRKCXBs2tiz+U692Ouye3tLd6+fZtd9KLkd+5kPNZo0d83p8S7JnYBj5LieZ0vEVzqT+AdkshViWZYS03caFCTOSeUuGsDLBMo/WwwPZ51gyeB0n+Ecw/pSpWZcy3HcyjOGXNM/P4N2veRHxPmlPSCHtT3pNtmuehIFUqOaJRn0ipWbMLE3BMuuBFVEmT3BNiGcLHoaD1feveEC5AY7J6YUDmUe8ITY949MYFyKvekRaCo74mYE4kTcRJKJ7tSSJd3TaLeJlGFLrvfUqGLLw6cBM+wawKg2TXh14j+jnqa2IWzZSbQh29dX1+DRYo5IsBQkNi6WolgoJwE710V34TRbnkbEyj2shRWMpj9TcEMMIV3eedkIEqYUwx4Wxdxek69D0zZT5ITKd0yaMpo4VxwjiP3PUHXMd5cFD427XjlkC1+LJqkiM4bvH30uA/xKgkV757Y92HnvF3dE6Pknrx79+6g7olNjEXuSQtT3BMgnvCbGZ3UxM5InIhdOKprElFyTTikq5YED9RdEwBHd03MMQHipotjM4LRLCK7JpyUGq2zgQAwdEe6AUkY4hUlyTMIEmuXy2WfC0JhJP3Mr4WcrNfra07o9aVRkXeDtxnkbMDWfTS7FeLS6fdpOPeku58lx6cgV4tDJkHuyWazWSyXy77fkJ0T/HEL5FX4/LHNt1G+Welxfy4qCZUoAd4mYoDd3RN/TvbnahMqJkbmcE94IuxY7kkpRLrW90TuiTgmEifi6Ex1TT755JPqDBAwdE2YsUT47j36+3yxsIuIJcGXXBMWK1NcEx9S8OTJk16kmMjwDkrpfpRvErkmPAho6fYOjIuVKNTLtuFBDPc/obezgRXP+g76moDi5v3AKnVVuvh1u/8n+rl3Ip3BrLmWx7tE+6Mds3Qs9e4j55VgK0z6HkHIRf4gbyulYVlhd8zy/UHoVumcwNuXctksxMuLEj5nHdI9sXLCUUnht2/fJl8aHtjdPQFQdE9ubm5Gr13MmHviOYJ7IsROSJyIvTmla1LC9zDxromd9MdcE7u16lxA7JoA2Mk1Mbg6V+SadJ85vF+qXMOlhEuChOO8a4OGMbHCs6C1UsI085pSyhsuWq4JgnCudB8znyX0Uk6KOS79oMpV6Er7DApTYXAoxDFx+2I/mcBV77A9Dvq8rRR0jLdjK+oYn4KmjNbrxLsmXnTwce7PJy3nFVsfnaP8upp7cn193eyeANvzb8k9AbbhXsd0T4A4OX5X98QnxkfM7J7oxCl2QuJETGWvk81U12RsZue//uu/krkmFtL185//PNx2H9fEbl+9egUgdk2eP3/e5JrYxS1KxLR1kWtSmv2Lav7zYyVBUgvlqiWxlsQIkA9WFtQhHtTPxAZRNPBZrNdrawiXhXSBOsGD4uVT7pz0neCBh9FscQ4xpeVhC073fyRaeoFCPYB6od8dT5lQ8QIFrqzwZrMJHU9//NfyTOy2NskRhXjVhIqvWAgMXeMWJ8UmgXgyiN0Tfy6f6p6wMJnqnpTCu0r4rvFjyD0R54jEidiLQ7smfnbn5cuXk06kf//73wcnc7bKI7799tv05s2b0DXhEsIMz5qNuSZ8obMSlnxxjS6UU10Tewyoh0kAeSiXbV8r/1kSI34wYzOtttj26AZRXLp0xDVh98QclCycCwXXhN73ohZxHE79O++zfwR9T2y/HxSWAIn6xWKRFZag4417C2VlheEmFxbUGZ5vjSjPxD6r354f9+trrm9KKZuUidwTZsw9sYmhQ7gndjuHe2K0do3/r//6ryT3RFwaEifiaBzLNfnTn/40sMFLTRc/+eSTfqbKZrQY6wjPronxww8/9DNk5prYRcrcFL6o8d9R8y9/cZzDNbGLOrAVKd3nQzfI6D9DbRYTiAcWpYFIyTXpBlQLG0xZlS6QMCnFyFOneOt+3YegYCt4bFyjwb54sPh9O6W+VHYv/BPln2DrSGbHFB1vS+oav0BX0jsQPuBeJ6WQrRbREk1w2DpgW8q8lC9n6+ZwT6LJIRMmre4JO+hz555MdU+mIvdEnBsSJ2JnprgmtdmWQ7kmEWOuCXA/m2UXi++++y6b/QJyEcMzZf5vX3bSLnB20WPXZJcqXd41SSllrgmX5uSZRxYpwLCUZ0mMtJYKjeCQEHSDJ6sOhG5AxH1N1ut1Vv40UfhJSskn7/auCX2cs+xrkhpnxrWc33KO+L4ndBxwz5OwuIQtJlIWi0UvUEClhe04NWGwcD2M/PkBaO9/0n3WfnvOf7Nz1FilQZ6c6T5f6J5w93j7G8jPuTxBZEure2Kvcajck+jaVXJPosR4uSfikpA4EVOY/QTzi1/8InzNKa6J4V0T67pr/OQnP+nvl1wTEyVA7prYrYkUdk3MFYlck1K9fC9GuEoXN2Ks9TnxrgmAzDXhUC4TJJwAb4IG2LoqY0nwpRlRfh1/yzOv9Nq9QEk0u9sNnrj8aVYCNXXCJFESPIZlgwGcpxAQl8up952xfaq7zyFYmSuJbV+gyD3JGjOmrkCFuZIe3yk+oiZa7L4/33DlQKDdPUkpd4GBoXvC508+r75//37UPVksFlX3xJ/753JPPvnkk949YY7lntQEyg7oBCiakTgROzGHa1I74bU0XTS4t0lEFNLlZ6UMnsWKXBPf08TWl5pzGTbb5l2TKVW6eNbPNyJLqeyasEixWUV7HXZVUhqGXUwRISWs0k83qLFyvzYbmyXBUwKvFybmmFgISi9Q6HOxQNGFUDwWeJ/n49TCHrO8EziBAirNzdW71uv10noP8bHLYZv+nOFva5W8SsnxJfckEio8wWLrTKj43Dug7EL7cy872hx+W3JPAIy6JwAmuyeeMfeEmcM9EeJUSJyIVvoT2aGT4H1fE2DYdDFyTZjINTGR4ssHRzNY5poY3jWx9eyacGJkqWQwr4vCCSLXxMdGc4NFvvCySIkEie+ybBf6UnJ8SYxElGZJGRYoJdekyy2xWVwTKYOQruRyTbAtrQpPOpJ74d9HixZe5t6fou3tri2We4IuvIvztlJK14vF4mqxWGTHHajYhLknLEyMsfwS235MtJSS4IH8XGX/3Jgocd9JKrknfJ/dE58LyBNKkRO+WCya3JMop7Hkntj6qe7JWFnhMaa4Jzs2ZdSkkWhC4kQclF1cE0+ra8IhXcaYa/LRRx/19yPXpNQJHtiGcUUlJYHhLBuXDPauCTBepcuEiBchdt+2GxMkPBtZ63Ni90sDkVJ8OcOvwa5Jcs3iaMDkQ7qyjtYImi52r82DlTQ2iDvEIkSNufcnt20/ueDCKLNjjfJKBjknKQ+p7JPjEzmUvnN8tJRES80x8SFidk7ic1hKKRQlC2oya+ts27ncEzuH8/cfhXnN5Z7UqOVNzuGe1EKqZwrvEmIUiRPRwk6uSU2YHNI14Y7wQN01sdtW18TgC493TSw+mbf3s26Ra8Izd6UcE74w2wXXh3bVBIm9nw0A+ALuhQjf32UQEkEzuX1IF/KwrnDQlJwwiSp0XZpImDpYPeYyx/81J5f0/58K/vy+chfoOONjyh9vviljd4z2VfHsON5l0sJPXJTOM8DWPSmFo6aUMlHCEzW+emFKu7knUef4knvy7NmzsFrjVPeEi7G0uCfAfUVKvubt455MDe+SeyIOhcSJOGt2cU1q5YNbXBODXROjFMYFDF2TKKwLyBst2rqxHBNfkaZ0MbaLtm3D72kA24u5PScaIJTKfUblQaOF49J9rkkKkuBBvRfovj1W7AZv/wJwWX1Nzpk5/q9L/q5OvW/s8v34XkIMhr1PepcEhUanGE4GDNwT/z4ef84AUEyO5+1S2naJr5U/Z5ckykVh52SKe1IKufWTTsC9g8Ln/n3ck1asuEt0jWtxT/jv6Brr3ZPSZKIQh0LiRIyx00npHF2TEt41sZAu49WrV1l1rigRvuaa2DoO6+LH/IxdlGPiw7fsYssixS7+/Np+PSed+mpdpRLCRinxNRqEdIOYbLbUREnX22RQnQuUoOvCunqB0iX3mtCxwRG6z3ERA38h5sbv+92tHSML3E8KZMLEjjF/rKVtflfWNX6xWAyEiQmiWlJ893mqyfGl85CJDjv/+AmVSKhE50E+h/K5NXJPfN4fkIsVO4/7pPhjuif+mjbVPeHrKlCfBPTMlHsiRBWJE9HMsU8wtb4mu7gmFqv79ddfp48++qgP6aq5JlHOiXdNIos/ck04hnnMNeH7Y3X8oxlDfn2fxMqzkXbBHishbO/dindNACROrgXFv3M4F7sm2M7uhnkmNkDqPtpZ9jUx0hnMrmuZ16k4R6gJaeRqZMnxCNwTuMkALi2MrjEjulAxyvPy7zPA90aqOSZ23+fGLZdL+KqCwHYShs+TUdK8D/cyuP9JVDHRbtk98Yn3x3JP2Pkfc0/G+p6U3qOUe1JzT1oEiuN8DyJxFkiciBondU2YUjd4ZhfXxGDX5PXr19ljUU8TYJgI78sHA/u5Jnd3d8ku0inlgoPzTaLwLp5F5A7xFsfNeSd8sY9KCI+FZvhbG3CABi1coQt5/Ds3iOurB2HbeHHQGM5V6coGi7UB5SkX8bA49f40tp/RfXM4+kkBuNwTAP1xl7oS3mk7OdDnhaV7gRKGdQGxW2KTFLW8NHtOqaSwuSe8jS/iAeTnQk6QZ4eEHehS3gm7J7wuykE5tnsCoNk98fz1r3/NHtvHPYkYEyhyT8QUJE5EiZOOqFq7we/rmkQXiVqlLgBV1ySqfw/krslYPxN/35cL5gtrqUoNC5LIHbHtW0oI15JaIxaLhc3gJhISfVItusHOYrEY5JtgO4Ob5ZukbtbXharx4ITHKUI8StLWNQEfI3ZeSOSeIAjxSpR3wsnxKSUrYNGHVJpIseR7z3q97kM7S+eRaBLEJ7kDw/MTlxtml4Qnbex/tu/m5uamP5fWclCivBO+790Tbq67r3tSclE4P3LMPSl1jf/Zz36WveY+7omqdolDI3EiZqU2e7JrUl3JNWFhsotrYs2upromz58/H3VN+OLFrokvUdnimnB8NBDnm5Qq13CHeA6FsMf4ua0lhE2A2C3uQ7aAvDt1P0ihWdts5na9Xl+t1+s+lIQHSGmbi2LbL+k1MtfkHEVJmjjjreXxLcfY/+zPbskmBxL1PUluYgCBe5I6YcN9T9L9m6SUhucCPkekVHZg+Zzjz0klZ5cfs9cCtkIlCoUtVT+MJoXs1rsn0TndSgrP4Z7Y9ce7J766ZM09qXFm7sn5nbjF2SBxIiIGJ419LdnaTIsP6Wp1TYy///3vaRfX5JtvvkkAwKWDvWvy4sWLgWti91tck3fv3mXhAcB4PxM/w2eP+Qvr1dXVILyLL+rmmli8duSc8HNLjdGiWHHL7+DbzWbjE+Iz1yTRjC27Jmk7W8sipU/ITZRrgm4gxH1NfCnhc1iEGOOQ+x9X7vK5IaDKXXYMsigBVc1L25LDvUgx+xJAWq1WWXlhOw8Aw3NEVH6c70f5cNG5y29n/ydP0Ni50s4RQH4utb95Wzu3ppR6IVNyT96/fx+6J8vlcpJ7Yq4JuycsWjgf8lLckx3yT4QYIHEiPDufWA7hmgCAd02AejhX1NfEw64JgKJrYve9a3J7ewtg2x3Y/rZk+Jprwn1MvGtSq8Nvr2NJ8D68i90U7hDPgwdgWLFrrAmjr7IDckf4/mKxyHJOuoHKovvuMmGyXq+z2VquGJRS8pWC+l4L9J4Aztc5EeKU8HHR3dpxYyWBs4p5iSYIuFt8SulqvV4Pcr6suAWfWzqB0L3l8Pxg20XJ8b6EMIsN7/qWKg4CcThXlGcS5e8B5dDamntivU+4SmOre2LXmKiXlu8a3+KeRF3jx9jFPdnnei73RLQgcSIOzhTXxJ8Yo5kdToSPEgD5ZG0zTHO7Jj6M6+3bt2EH4dZ+JqUcE3+BtIvsarVKPryLBYnlpvjZRZ6p5BlKIK6cw89BJVQjYrFYpOVy2ZcQvl+16ENJNpvNtSXhdks/g8sztcm5JvSvZBW6UmUmuXXZhTneV4uWuRaDHMXBsQOaLEAXZonOrUxdUjyA69VqFU4W0KRDKlEKAY3cExYgY05udy4Kc1L4XFtyT/zj0WRQSimcGGLX29wTO+9798T+LrknNuHFosTcE74utbgnUdf4knuyS+WuEnJPxKGQOBFMeELZN6RryiyLn8XxfU2A3DUx2DUxOJyLb7kqCnAc18TPvN3d3aXuM2bblFwTvsCa+PDhXSkNO8T7izYPAnzFrigZnp9jya1RkiuQj1IoP2QQ0oXtIIjDubIqQem+ilfWAA7ONeneczAo24fWAeDc7yvEXET7Znff3AzvnmTHYkqpr9y1XC45/+uqC8e054YOCjAspBGdO7zw8O6Jd1ei81bUPT4qLWyvy+5Jy4SQT5T3IbrePfHl42vuiW3D1xoTKjZR1uqeMIdwT3xo18zoJCoGSJyIWaiVDy4xxTUplQ/mk3AtCZ5nnIxTuyZ3d3cDseIvkr76jF1gbVsTHixIXEWr7Pml2O0oGZ63Q0OCa/d8e9+ErqJPV+Wnn6G1via8YNtboU+C77Zfdt9h9ro02DprjiVqDvk+uwi2c18eEf1pIOUuyiA5HlS5ixzMQeUuAMv1em0FKiJHc7SAhvVSAoZCpuaYpFTvf9L/s8hDvPj8WMo1GXNPSpUWF0HjXe+e8ARXVO0xqth17u7JPrknKissxpA4EVXOzTVhajXdx0oHR66JzVod2jWhzwh/318wS3X7+SIN5K6FrfOVvFKKq96UBgFUVSe1Ynkm3fMy18T3NUGeX8KJuDYI6l8Hhb4m9ve5LjUu5X0eIqfeL46976W0LfmLraDwuSeD/BNQ5a5EPYfouVZOuG/KmFK56WJK28kOhs853Ak+cmZ9n6aoEmEUzpXS1lm2BrYGTwTZ3/4+N2O0czqfz2vuSXS/xT354IMPJrknnBy/r3syhRlKCz/ME43YGYkTYex8cji0a2L48sG1Cl0RlgQPxK6JzViNuSb+YuNnzaILF8+4mfBg18Rm6vh1SiWD7fHoIsyuR0u/AHtuaRbTP1a5zWZQOc8EQYUurg7knBObxe27UtvrcoWubt2DHTwLsS90fGSivjuGfMhl71w616Q/NlMX1gXKO0lbB6Y/9mu5a7VzSyRW+L7PSbH/xW8fTdrwOi4eErklkXvCE0x2LvcTUL7Z7j7uiQ8zBtrck+hayO4JM+ae8DX5V7/6VRjaNWNivBAZEieiyD4nj6nd4GuuCVfpKsEhXWOlgy10a1fXxCqxcClhc01KQqWWa+LzTtg1ubu7G5QMZlHh1/lk0bFqXPxcvshHrkkUG25w08XuAr/wIV3r9Tob8KQu8baLbw+FiX0GkBhJZyhIUsNMthYtJ94/++MIQWJ8yvueWJGKvpLeZrO57o7hrHoXyD1JjlKfpMg9AXKxUhMgPtck6h5fykXxBUUMf072PU+APCE+Ct0FkLknds1odU98zol3T7hbPF/bOKSr5p5waFfE3O7JxMT48zuxi5MhcSKAPfqalE4+U2ZUplboAoAnT55MOpGxawJshUnJNbFSjzXXBMCghOTTp08HSZNjuSY8Y2fb8YWz1BGeQxuA7QXa1tlFulaNy4dT1GY2o8eRh4n0ronNqsKVK6WqQFnDt27dVTc46kNG0A18eHBHPRzOZhGihVPvm2koTHr3xIQJ6JjsSgr3eSfJuSf03AXuj/3+fBCdM/xSq/rnHZNSiJffnp0VC+ey9bbu6uoKPAE0lmvC96OEeCB2T+yaMeae2PUGQOiesNM/Ri2SYKp7wozlngAK7xLzIXEiBhyz4SLQ7pqUqnTt4powto5dE7vf4poAeVKkLzdZC9+yWGdfmcsuminlVWdKHeHt4mz9TyzJHRjOPLJrEiWitrgmdstx5oa5JnB9TQD0VYCQV+kKS5WChA8uwD0R4hwhQQIMC0pYZT1zK/vQS+RV9HqRsl6ve4FiifGLxbYxoz8v1NyT2oSIvV4tKd7np5hg4YkZXyzEREmLe+Lv+4R4756YMIncE5588pNcPCHG7glPoO3ingD34c+cnznFPZmjapcS48UuSJyI2Ud5JdckOrH5bvDHcE2A+1kpO+kbY66Jfw1zTbicpE98L3WB91Vi+DEgzzdh0eLzSPhibBdq33wRiGcda2FaY31MQILBBgWuOdsCnTChGdk+PAQU447trCyHc2WuSfe5s74mNVJl9ngK/nW0aJl7OSb0fokwl7IP7YLLQbGmjBgWrejLfZNjOjg/8OIpnWtaHRN/rvN9n6Iy69496T5H1T3xIbqlcsJ8TbDJLL5+sHvCfwN553gPuyfRNY2xybrIRRmr3FVD7ok4FhInj5udw7mAeEakdmIaa+gE7OaaGP/yL//S3+eEwSjXxB6Lck1KrklUoQvIQ7t84nspfKt0EbSLqK3z4V2cR8IuiRclPqckKiFcS3AfS4qPHBNQIjxoJhZuoJPSoL9JVj4YrqeJS4TfacDX8pyW1xFibnbdN3fYl/sBvjVoJIcyKivcV9BL1CDVFut5gs7pNPeEsWPXuyVAfL7x29p5pZYUz46J74FSalDLooSdk+vr6ybHhO+bS2LXAHZPbJ13T+xvEyZ+YsxCu7x7wknxQN09Ybx7UuO//uu/0j65JxE7uCc6+T5yJE4eL3sJk6lMdU1KfU0i18Rmh/7xj3/0drfdjrkmpVwTns2q9TWpuSbd5wUw7ALv7/sLJNfiZ4fEC5VSR3gbHJRKCNdivFtdE54F5UaJNlCB6zwNF8e+WCwGfU1S7pj0g6jufzpLwbDPgPGxLOfwGwj476M/1jsGAsXCMDk/LHXOCeWg9Hkn3JSRq/ghCBFl7HMA8eRI9NySY2L3eTuueujDufgc651qX6krus9ipdU98X9HhVjYPbH8E5to++abb8JrG2NChd2T1r4njA/tikKzgdndE/HIkTgROzE1Ed67JlESfKmvyT6uiVFzTSJbHUBTXxNOho9cE3ZOai5KFFqwWCyShR8Aw1AuXtf9j8WLNV/c7c9aI7TINYEbzLhyxLYsuwFK39fEmi6iS4RPXew6utlX7p1gA5vulj96FtJVGoCeYhHjnMNvcOr95NQLkBWT4NLc5pz4nkTcGLV3OelY5kap9txQiNj7RueWlhy3qCpX5Aqze2K/e8lxrrkn0f3IPbHbOd0Te4/vv/8+vXr1ahB+POaeHKpr/L4o90RMQeLkcXIQ16Q0WxK5JrUTH7smLEx2cU1spsngCijmmgAIXZPb29sm16TUZLGUbxI5JUwUysUX0CjfpBTmwE0W/aAgSoKvuSabzSYLv0DnnqAb3NAAJetrQksfJoLtQMcPcuztgG3iLro/JAiE2BF//KTUC/5EBx07JzZxYKFdfe6JLUBexIId1OAcEZ5fatUBWXR44WInBy9YzFHmc1c0wePdEx9W6yeKvGMS9T4B2t0TIHflS869YRNsY+7JHF3ja1W7gHJi/Jh7otLCohWJk8fHQYRJjX1ckwjvmjCRa2IzTVw7vsU1sft+potdE7v41FwTvpj5C17JNYk6w5cEyXq9Hly8bXsWLN418eLDP8aCBc41sX81pT4Rvg/tMtfE+pqYKLHE2iAh3kqS2mv0nwd5ZaGTkkZmprVoGVvOAQuVTPcfKNltUAK8d08oKb4/fq0CX+eMLhcd9lrd6y78uQbkroxVCBzLMeFt7T4XB/FhXr7KIYsS+35YtPiJJO+Y8P2p7gk78aXr0BT3hG/ndk/8Nbslf3Qqck8EI3EiJjNx9mPA3K4Jlw/mW55hAnZzTfjiwfXq+cJj4oPr2z958qSYRFnKL/F/+87wfvYv6mUC1C/eduFuTYZfr9dps9n0rkn3WQCKJe++s8Vms+lnURfUDR6UXNvlmWQd4bvF+i0keu3BgO6xDyzFZXPK/Tfaj7u/zdUw57d3P0HHb9pW6+ISw75rvIV48XHcT2xwQQ0gzi+BKx/MosPuA0PB4idpoqqF9jyDz73duS2bHPIhuKW8kznck1reoxG5J/ZYqWv8hbsn4pEicfK4OJhrUuoI75Pnaq5JqRM8VxmpuSZMKVmw5JowpQ6+QD4LxmLELkbslEQXslJlLk7ArCXA80WXK26VmpEBw7CHltLBJdeEQrqyTvDd3UVKadkNVvpEeC5F6sJClt3SJ9TSQIIHFCkaWAkhpmOChIWJHXN2LHdL30AV1JjR7ltBi85BWXaTE/35oHNibOIiC9NCxT0p5byVckz4vOcFS5R3x6G33rUGhhNGpUImc7snUcXIly9fFt0Tw6515+SeTGnCzATjEZ30HykSJ4+HszjIW5LsvGtiJ1OuOjK16SKf2Nk1AYYzVi2uiV1suN59rdyk4UtVjjkn3Bk+Ko1ZEyJerPiBQM0twbCSTyZiQAMaAIvVasWzp1koCMgxSdQlnnol9BW64FyTYwmSNGHmWYuWuZdTQe/NxzQnx/fHa3J5Y5QYn+WfmEhZLpfmqg7OJ37yg7Hw00LoaZhjUhIsJXeZqx7bOu6H4ieMuOx7q3uy6BrzRu6Jb9A4VlKYsWuad1GAedwTDrHe1T1hplbuUniXACROHjW7nASm9DbZ1TVhYeJrs3M3+BK18sHmmrx8+RJAOdYXmO6aRBct24ZLCduFzleM4XUppbDHie9l0lJqky/kUZWcyDXh5Hfb3t5mtVr1+SHsmlBYV19mdLPZXC8Wi16oUJ+TrHQwKImW+5pQfPyDHBwKAZxGHPvKXdhODPS5Y+iS45ML0eTSwra+C+XsK3dxU0ZjsVgMJkM4xMtuo1LCpZw5H6oauSd8PuzOYYm++36d7y0FlHufAMNJqPfv3yfuDg/E7onx448/FksKT3FPuGs83+7inkQRDHO7J0qMF2NInIhZaLFxW10TJnJNjF1cE6OWczLFNbHXKDklJlZ4xs0e8xdBXueFS1SVq/UCbdvUkuB5GxSq6thrgVwTX6ELruGiCRNQMzdsQ756cWOvdwl9TYR4CPDxZYc3KPoJVFo4UWPGRA4KF7fgrvG+ahf3PvHnoxb3JAr18v2aau4JMCy7zqG1wPbcWyvtnlLdPQHy838t92RO94TZ1T1h5J6IUyNx8jgYnDzmzDWJ+M1vflN9XkuFrkO4Jt9//33yromvLw/ErokJC3ZNLL64Zu/7Bow2E1dyTXj2rrULfC20wS70tSR4u7WZTF8yGG6QwQ3X1us1d4ruGy5aKBe5JWHTRV+hy7TQufY10aLl0hejVrkrkTDhvidcuQtbJ6U/rul5mXviC2oYJfeEPxO7urzOnBE+f/E5kV/Lh3hxM8aU8nw/n3Pi/251T6Ky83O5J3b77bffmrjayz3h0K5juCcT0SzVI0PiRDTjrdjabMh//Md/VEO6mFKFrpr1PKdrYvfHXBMAza6JiRW76PmE+FL4gHdNoqpcpS7w3cU8rGLD29O24YWfXRMbOPhSn3DJs1ZW1JLhOZSLKnRd8wDGlu67tNfuv49oMCWE2J/o2Oru8zE+ECjIu8Rfp5SuF4uFdZI38bKkY3vgnnT3s/NS5J4A8QQKn7Nq90vnRRYqfK4t9T3hczY74d3nnuSe2Lo53BOrPvnBBx8Mfl/vnphAidwTYx/3pNQ1nvHjBVXtEjUkTh4hczdc9LMjkWvCIV2Ra+LDuZjWbvD7uCacDP/jjz8OOsG3uiZAfmECELomwDbh3S5yY64JUO8CXyohjIIIifoPeNCJFcs56coK964JqHSwCRNOhE/UF4EGOH35YPU1OZwAO/bnP/T/eurPfI6/8UzwMZcMbHPB+pDNtA3NzJxRCu/qj/H1er3kc0X3mmm9XodiJKU4/81vBwzz52ruiRcs/FhK29w+H77FX1DknjBTKndNdU/sWjXVPeFJO4avpT/96U+zCIVd3ROgLFBUuUvsgsSJmMxY/OgurgmA2brB7+Ka/PDDD9nFIapHbxeVmmvCs2gp5a6J/c0J78z19TW4zn7NNan1MkF3Eo9itMd6nPhbZrPZLJbLZVp0DReTKznaNWPLSgYj75HgQz/U1+SA/+s589D+n1ZOuT+Pfaf0d+iewAkUf6zb7WKxWLJ7Yk1a7RySiJY+SyZmUmpzTMZy8fgxW2eihM/JpYpdLe5Jqe8JXzvMkR9zT2z7VvdkrGu8XUejEOkp7kntul5C7oloReLk4ZMd/Lu6JnYS8SeXc3FNDO6cO7drAmxnv7xrYo8/efKkWNnF/ubQAbu42cUPQO+apJSKrokvj+lFh12kUYnZZkrrbGN73BJdecBC4R5ZIjxcwiyo6WKQMGvv2b9lSrpuCXFI6Djrj3Wu3MUV+dI2V2xQJtwf5ymoyJeo8IU71jMi98SLF6DungBx7yd6X3CIV3ROrlXsAob9T8bck1JfLFsXuSe+IWPNPfGlhb17wiFdc7gnEbuEd01EF4VHgsSJaGbspPKb3/zm5K6Jd0+YXVwTb8XzRSaqysUzaiXXJJqli1yT7v/oL6q+PCYwrMQFF67Fz/ePlypz+ZALbPNLBgMWVz44G6yYSEnb3iY+38RerxcjxxYkqTKrrEXLKZdj49474f7ckJJzTiw5PlGD1WAyom+waucL5BMcyUDDOci2421K933vJ6DcQR4YhngZ0eQRr7PtTKTYuT5yT7iccBTWVXJPADS7J0ypCbHh3RPO79zXPYkmKHctK1yYTJVAeQRInDwi9nFNImEytXzwMV0TALO4JnwRsQvM+/fvU0ppYN1Hron/uxY2AJRdEyBOgPdhC7WKNfx4VJnLr+MynjSoCF0TbtTmGi+G4VxRhS4A3HvhQQ4AhWjlWMeAHQfc9wQuDwyFssJRRb6gyWp23PM5hYtutPQ/sdvIPWFhEp0nfQf5UoiXwQIEGLonto1NSPkKXnZtSOn+WjHmntg1qHSNOqR7AuTVMZ89e7aze+InKIXYBYkTMUqLDXtM1+TTTz/tH+MZorlcE5/8Hrkm3WcdzJZ514T/riVccnfiyDWx7dk18QmfmNk14caLNGDpc026uPK+t0nKex/0t3ADlfuvdFihyw+WhBDHwR97idwTuMT4aCKCC2CAJiQ496QTKCmlrXvCJYNL5yIXkpV4G74P5GLFCxFzTnxREQCD86xfz+5JNOnEf5ca8Ubuia2LchyjksLAvO4Jl+evVceM3JNacvyYezIl90TuyeNE4uRhM8cBHL4Gn2hKPU0O5Zp89dVXWWjXN998k7xrAgC7uibAtmQwN18EctcEyEO7prgmAMCuSS2MC8jjoyPxYTOQU1wT/5gNDvzF3wYSVnWHq3TRQMVEyHVKKetrAhfiwYMMbK//WV+TfUmFGWItWi51OQbUBHVwjHLuSconJa5SXpVvMCFh5w2u3GXwuabm7ALlksKRWPFCxDexHTvX+vV2Do8mnjh817bna0NKQ/eE3Xm7zhzbPfG0uidjpYWB8V5nQtSQOHkkHKrjqp2ATu2aGFGlrhbX5Pb2NnRN3r59W3VNuEJLyTUpdRm21zLXxF8M+QJu4VveNQG2bspYE8axpHiujIPtrGk/MOHGbF2uCSe/WlWuXqSga84GSoTvnr+Ac03of76YgZwQx2SuY6PluKH7NuAehHN2x3ZfSrg79k2gcIGMYsNVW0pVubx7wucuoBzqZbd8PkWXQzNWbMSflGwdFy2JJp/4/ph7slgsBnmN3j15+/ZtmtM94VBom+yb4p68ePFi8J4l96QU2qXcE9GKxMnD5SiuSYmSa8INFxmesWlxTXh26M2bN/0skTHVNeHnmuU+l2sCDOOVTaTYRdLWRxdILitsj5Uq0ZRCvPhxBBd7dk26XiZ2P3NNbICyWCyWbgDCA5M+3yS5XBO4GVlQjwU3JhBCHBk7Frv7WeUuUO5JIvfEmjC6EK++KWvX/6gXJ9aYcbVaLew9fOgWCsnw/jwXVSQsnSftfxwr0w73Zt49SSkudhL1u4rcE19OuOSemJM/l3vCtzbZF1FyT4A8vMuo5Z/U3JM9q3aJB47EiSjRbNv6WZKXL182jTKjbvBce73mmhgczmUnZK50UnNNuEIKuyaGrZvimkR/+0ovfhTuLsIAhsmai8Wi6prY/dpMYqmHgIVOdJ8XcK6JDSYSJcSu12vrBJ2FciXXdJEGMX3sOb3+bC5HOoOwGy1aLnEZO57oXDDoeQLk5cMTnQNSSlfr9fpqvV5nkxQmUNL9i2fnGjtn1ZLho3Oaf6yWl2fuSa3BLQsSXs+NcsfCePkaYdcWX+Exqgp5zu4J0xLaFTGzeyIeKBInD5PsAJ/zoLYTS2s8ack1YWHCMzXAfRURO1GOuSZ2y02oADS5JgB618RmrbxrAtxfOMZck9qFyl/IWHgkGh2Uqsf4ssHeNbG/S65JqTO8d02APubcf77BwISdk7RNgs2q9mBbdnTgmpT6msw5wBJCjBMdT1MrdyVKjgedE1LXlBGujLg1dOX8E3u/lMrhXKUcE6BcDMRXNATyHL6xMC9eb+dyEym1CSogv05Yda6ae2LrztU9+Z//+Z9B7igQuyc2aTln7om6xj8eJE4eHnMcrM2vsatrwkSuidHqmnz77bd7uSY8W/Xs2bPMNQG2F5mxLvB2kSp1hbcLolETJLbOKltF9ftrie/2eCkJHhhWwgENRCzPhBomWq5J39eEBiH9wASUDJu2gmaQa3JKYbGvGDr35VI4xv9wyPd4qL8Zf6buthcmoMpdGDZh9eeEPufMzh0WKhoVx+Dw0pSGCfK8jJ33fB6ed094u1qYF5d3Zxc8ck8MKyvP1wp/LbGqXWPuCdBWuevVq1cADuOe+DDsSKBMufbbJGcU2qWu8QKQOHnw7OCaFE8Mj8U1AbYXCnNNuB69jyUeyzfxlbpaBIm/QPKFt5Z7ghHXpHTh5wctxIsGDlY22AYlFk/eh3RQnHlWShTdYITfF9vByNH7mtjy0Dn293mI3+ES3mNOTv1b+P8pqtxluK7xLE6y84HrHB+WFU4pP+c4l2PUPamVUi+FvfrtfJgXCxVujHt9fT1wT1IahvOaKPGd49k94VBhc0/YUZlauQvArO4JF6jha3bU96TEkdwT8QCROHlYHHXU5V2TX//615Nfo8U1sRMpc2jXxIsRg6uw2IWr5KLY36V8Ey9IolKX7JqMdUb2F2xQoihGLvJA3nOAqupYfHgYxuGq9PQhXd12WTK8vbZ9BdGASAhxWvxxSfft/MACg88JWVgX56HAFcewc4rvHh+VNMeE8K7W+1E/lOg8zILk6uoKfD5fLBZZR3k/MWXXDc47qbknHEps67i8/Zh7YuFdwDzuiSdyT3zeyYncE11AHiASJw+YY7smv//977Pnj7kmvnRwyTWxEyn3NbHbuV2Tt2/fZjNatp5ntEquif1d629Sc02i0AIgT2S37cful3qb+IUEw+C+DR5Wq5U5INwRPhuEpPtE2Ky3CbbhXMkvKc3b16RGapgt1qLl0pYjkbr3GhzDoPCuRJMWicK6nIvSlxVerVbLLjE+GaBzz2KxGD13mSvC57pSoRC+n9K2Y7y9X8nBZkFi602sAABPOvmJKXZPjCdPnvTXFHZPfING/gFa3RPjGO6JEYV3/dpNUso9EbsgcSJ2Ysw1mVLJo8U1+frrr9OHH36YCRNgumvi+5p41wQYXiA4FrjFNYkqdRmRUCnFOu/qmvCFfmzmEdhesBl07gm7JnB9TRLNjtoghBuvJQrhsNcE8gpdtcHXXIsQD5FjHjf0t50iMveE+p5EuWgmWuwc0rsnPv/EWK/Xo07vru4JsBUhPqQ1pVioeEHC53j+nvxklXdPLFH+6dOn/WMW6nVJ7gmHdvlrvZ+krCH3RJSQOHk4ZAfnubgmxr6uCRN1gwfaXBPua1LLNeH1pRCvsSpdwH0ypV3UVqtVmBhfqhLTXYTDBPfa/cg1iS7q3YW6HwygC+2yeHLua5JSWlLPgj63xIRJotCNtA3pylyTqEKXEOI8IZHiJxX6yQsEfU8SlRdH7rJedVX+srLCKZ+8CB3dSJBMdU+AYU5KqciIP0dH7omxi3sCbCfB/LUnck+A8jXtEO4J9xnz1+qW5HjPIdwT8bCROBFVoprkU1yTseQ533ARaHdNpvY1GXNNfK4JMBQr5prs0t/EC5WScwJsL6x2IeaL9Nh9BK5JFBIB5DOG/HxzTVarVT+Y6HqbcLng3jnBNqacq3QNck1SYVY2Wj+FNDILrEWLlniZcHz1AsJAENpli50r2FnlviebzWZp7gmHdzF2Liycvya5J/xaQFyEhLf127S4J1EFr8g98b2zSu4JV460dcdwT/gWAL744gsA5cR436wxyj0Z6xo/1T1RWeGHjcTJA2RO18TY1zVh/EwMgKO7JsYU1wQYVuZifH6JXcyur69718QuaFHiJYDsouq7G9dcE74Qt3SGtz4CdpHHdtAxcE26pQ/n8t2gXW8Tdk2yGVH7P6wKUDQ4qg2iaosQYjdaji9fVQ95WWE7Z/Rhn8k1ZaUJjEHfExMoFuIFclBA5YVr4VygCRn7e+y+nYeB3L0G8kkb756YkOJzvS+AwkJkF/fEXtOXFD60e8LXX540/Mtf/lJ1T6agrvGiBYmTh8FBRmf7uiZMlEznXZN/+Zd/OZpr4ptgtbomY13h+eLla+KzUIkS4G3wDgz7l/iLsb8fhThECfV8IY9eC+SadOWDs27QiZqt8aCD+ppwrgm/HwCcXEy0DMRO+fnmovX/nHN5rDyG75nem11Qg6t2cd+Taz5X0G3f96RbsopdEfbYlF4nY/e9W1LqEM9hXrVwLlu/j3sC3HeF5+uad0+eP39edU+4MSMwzT3x3NzcFN2Tn//859XckynuSQ3lnjxOJE4eGOfkmvzP//xP8jMsdoJjouS7c3FNWvuZeNcEuL9IpTQM8SolwAPbq3PUv2TsPt/6daDwLmAbg21VcYBt00VLgk+UCN8NOK55SVuh0odydM/xJULtf8sqdO07SNtlaeUUn+0U/+ecnPp/fizf9Sn/P/q7dzg49wQurCt14Z/ozhcpqOiXAveEHV0+Z83pnvhzb2nCKNE/zRNSvB4Yuie2HU9qRe6JPdeuOZF7wqFedh0ruSdMzT358MMP+0nA6+vrzD2Jrsl/+ctfUnT9NlpyTww/puCJ0CnuSWG8I4HyAJA4ESEtromfGWmp0MX2cMk1sRPlsV2TaBbL2/NjXeD93/Z65pqklAuSaPau1Hxx7L65Jr7hYum+Jahzp2YaJPShFwjiyGnQwYnwNoO6oIt3lghfGvQIIc4TOl7tGLZjGgDsWO+P/ZTnnmTOCa2/WiwWvXtiAgXOPbFzR+08hmDipdUxqZ1/S2Fe/N1E7kk0UeVDgNk9idx6dk9MmETuSakhY809KU3yMRzexe6JUco9meKeTAnvUtf4x4fEyQPi2K6Jp+Sa2ImMZ13shFcqWQjk1rOdUK2vic0EzemacPzvFNcEGFr57JrYhcsuXmPJl/u6JlHVLrvl2UPLO7HX4caLKYXlg6/Tfcx4VqELNAtqs58UPz4Y3BySlI47q6xFy7ksx4Dfr3NBM9cVLkctubLjoNCu9XrdF89g15ZzT+wclVKKnN9iyGqrY1JzrkthXuyK+BxDH+Jr2/HkVqIfa8w9sckzdk/89SxKimdKOSc19wSIr83ePdmlcleJaEK0BbknDxOJEzHgEK7JF198MUiqM0quCXB/An3z5s2gr4nNCNkMkb1WKRZ3LtckpbYu8OyaAPnMW61sJd+f4pogEC18sbb7UUnNlFJar9eLTtz1DgioApeJEa7AAxImicqD0sv2n8V9Fxc9QBPiHDnkcWXHFiXGp+0N7Jgf5J5wSeHunDFwT7pt7byTnbPo/JSd5/jcFvRu6rcpuSSl+160RMKllndSck+iCa0x9ySl1E+gRWFdU90TpuSefPrpp/39Q7onxpTJzx3cE10QLhiJk8fLUV0Thk90fALkEyO7Joa5JnYSZlFSq2Iy1TUBhv1Mav1NvGti61i88GN80fVVu4DthXGKawIMRUupyg1f6C2ki2O+LRG+C+3KEuHTfRWefvYzub4mPHBAkAhvfwshLgt/DKft5APouO8FSqLwLnfO8HlqfRENynnj84i9T7+O70cl0n254LH7fC7252Z6LwC5IPH9SLx7wsJlinviJ9GAPKzL3JPnz58DGHdP7Po45p589dVXRffkX//1XwG0uSdjAqUlMX6G3BNxwUicPBAmHpzFE0PUcHHMNRmDXRM7wQHbE5+dCO3EyCdQc00++OCD3jWhz1EN67IT91TX5N27d4NSkMAwbtjPmDE+3yS6mPmqXXxRnHIfgWhJaRjeZdsGSaSDcC7u9mzhGIkGGG5Z0nMtOZY/S5YIPyfpDMJptGg552VuKN8kuWVQSCO5/JM07By/3Gw21pzRnpvsljvHIy7qgZT2d0+AYYiX/5t7sbhzUA87J1GpeR8eHLknY/1PorCuMfck+h3ZPeHJwJJ78re//a3ZPZkCjzXGQruUe/J4kDgRe+MbMNVcEz7BlVwTI7KeLbGvJRn+xx9/TC3d4P1MVeSaRKFdvI1PgOQLGW/rO8TXLpAt9314F/cx4Yt6SluxAooTp8ezGU8eVHATtTSs0NWHZdjr2sCFr+FzDbT8IoSoc6hjju735xncn1cGxTTsnMFhXujyTlLn0trz0rbPkp23+H52TivdB9rcEzsP8zk5Efw3n8d5GxYwNhFlTknNPbFJrydPnvTXHBMjdk2yYi58/bJrmndPeHKOJ+385F00+Qeg6J5YqDWQuye8j7W4J7/+9a8xFVXuerxInDw+Duqa+NkTtn/ZNeHku08//TR0TezWXJPXr19n7skU16TUDT4qIRxZ77VQrtZ8k8ViMWj6VQst2MU18eENKMwm2t+cwJ6ca5KoiVq6H1D0JUFBuSZpm2eSNVEDCZXBjiKEuEj4mLbzCLbHe38uSNQjKVFBDc5b43MJSJgA4AIdCUG+HJVBD90U0Pmu1TGpuSdXV1ejobo+76TFPTHBklIKS9ubYOEJtFpS/FiIF7ANkWZK7gnDk4tjXeM9v//97xMLFB5byD0RHomTB8Cc8ZZT8kyAoWsSUUqE93z88cf9/Vq5Q29d2/q5XRN7jl08olkwX7HFnhMJlbu7u9QS38wXSrstuSZRVRp2TViscNhX5JpQWU+b8eQQjGteh9w5sXCufiDRvdHgt0tnEOaiRYuWfNkF99yU7v9IdD7IypCnbd5aVr0LW3clc0/gJlMM0CQMr/P3OdTLr7P79pzaRBCfl0vuCX8vLe5JSmngnhj+2vT27dvBJNpU98TW261N8nn3xCYHv/rqq/Tpp5+G7onR4p7MgXJPHicSJ4+LUdeE2cU1KYV0/eu//ms/61JyTf73f/934J5418TCumrJ8JFrYgKl1TUZKx3M63y+CW9n68w1KTVf5L/9RbJ04fQzh3zBjmKw7TGXDJ/FiXfVc3hAESayprw6Vy9Outfl7yGlPQdBQojDknYQNFy5i8sKw+WepLziX38+cRX/+spdfE4qNWX0EzF2vgPiMsOlSoetIbTcnDFqwMjnf3NPzF2vXUuePHkSuie+nDAwnEgzYXJ7ewtgP/ekpfcJ/Q/N7klUxfPXDe7JGDX3JBAouvBcIBInl89sB14tnCtizDWplQ/2sGtiRNazzfjYjJBPBHz+/Hl2wuZKJ7ZNzTWxGSwO7SrNftk6dk64NDBfwMw1qTVftPveDQGGtfrhZgp9qANX5PLPYdeEK3RtNptl13ugD73gmU7kM6AmUCwBvv8sxxQjuwyqpizH/rznjr6ny3D/jvk92H3QOYm7xnfnimzCA12/E85fW6/XV3QeWnJYF70un2dSSrk7bNjjc7ontcaMPu/k+vq6D/eNriUmREyU+IqQdo0y56TmngDY2T354IMPik2OvXtS60lmjLknv//97xMwnn/iJ0unuCfiYSBxcuHMYWO2ND/axzUBtrGqn3/+eb8uimv96KOPACDra+JdE6vb7meEfFiXTyYE7i8okWtiFwpgWJVrbPbLJ7n79d418dv6mbrSLF9tXemCvNlssv4AyJPhubLOwDWxmHAWKujCL9K2I3zmmtD78MzqxQ7Cjv15D/ldHfLzP6bv6RI41ndglbvS/Uo+B/ShXcmVJcc2Qf7aim2gwT1BcI6plUyvlVkvuSf2f9XyAQGkxWKRhXj5xHnvnvz/7L3Lkhs3tgW6kMkqvayHpaPr2x19IjxwTzTVD+gn/D2O/h7/hH/AU4888IlwtMOhK1vvRxWZuANiIxd2biCRJKuKJWFFZJDMF5OPBLCw1t6bYaknAumLcumED6WecMV4wZx6wglsrLTCVr8PAE+fPi2el7HUVp5DU0+uPxo5ud5YcsNV73to1YQD4Z8/f+6ANH3w//zP/0RL16tXrxxgqyYCqXira5pYqom2dQFpgCGTFCsrl57psnLY87WxciKKilZNZD8rW0xOIbFmAHk/3fHyYEG2Ozdmu+m6Lqombgxendi5qLZJJCthuwwaklgT+Tqu22CuoaGhHtb9HZ5z2xPVEzdmAVyBSInO3oUxvXAMju+6zvV97xi5goysoshET6k95TZXqyi5wHlpxzlFvKWczKknArZ0yTk0YTm0eiIOhJx6YjkZGFZaYcG///3vxNr1yy+/JPtq9SQ33phTT+YC41v8yfVGIyfXGIdUTUozFodSTRgl1USgVZO3b9/Garcye2TFmVi2rrOzs6TxZ2uXdBDAfMFFWcfEgyH7SKdUUk00KcGM1UB3oka9ksR7rS0QQDY7F6cDZgtXJCZQqYORxpvoWc2D1jVxVzhL3pa2fI7LgeHCOSfqiSNlFmkiDc4AGNucYCvtAfTDMESCwlbUruvkPeNzYEwQAkM94bbSei7H61iTXOISAAkhKSknWj2xlHirEONVqicyWVgKjM8VZQSm9q6cevIsEBTGodQTA22m7BqhkZNriosqanco1URgpQ9m8AyNqCYyu2M1nqKaAPlGGMjbuqyMXUCqmsgslnQ0lmoyF2/CM2c51SRn5coFZvJsoKyTY4A4QnDyGJbYaYbOOKomMngIBdByg4dowXBh9rPbjgiqMnQd4UCqoeGLx0WQHHrNbYKoJzKhkdQ9cRR/AqWe9H3P1tPYtvGkyzAM8bUVHC/tpW5XdRsq59YTQ3OphWXfOeWELb46+6Pud+Q8V6WeCObUEws5a9cvv/zilti7BBcQe9I6lGuCRk6uIZYSk5z8eZGxJqVAeA64A7azNKKaaN/rEtVEGmpt68pVgddqip7BknV6losJSSnexJp5k/32VU0Y0ikDqQebBghRNQmde5JJR4LgoQouIk0d3POspqvM0NXQ0PD5gu7zOBFiZe6C0daAguJdSLoRrKOs5PZK7Y3qCVlU5a3N4PiSelKy1FrtMLfd0sYDeeXEuXGiinHM6on0z6KeAKnTQeJG//zzT8eTj1o94axeGmLtArbqiZ4UrVVPdrR2tY7pGqCRk2uGi1JMgItRTaxAeIE1MyNVarkCvGCJaiINN2fryqkmPJtlqSa6MjwTkpJyUpp5W6KawPBGIxN/wh20kBQ10zhJHyyDBjcWXJQ0n0mGLhk0YI8MXW5mJrYtbWnL8SxLoI5zAopNi3EnkkbYpTVPEuUEKjAeapKF2z9pP63geMDOdqjbWd0Wy+fKpRaWNt65aWp4JiS6z+D+huNQrOK/OoPXRasnGv/zP/8zqRgvcaMMmYzUBOXJkyfJ6yNRTxquARo5uUY4JDHhGz43S3FI1UQatJxq8urVK2dlC1mimgDbGSSBkJFDqSZAudMR5URm1NbrdbHYou5gc7N1wEhcctm65CS6ACMM1USUE04dbA0WjGDVhJwAib/cAUn2nr0HOw0NDVeLJUSG657AyNzlVPyJK0yGgFILI6gnoc3quG3jZB9IE3MkKorVblptrZ4Astpsec3V4IH5uBNGLpaRcePGDbB6IhNrh1JPRDVh9USnE2bUqCdAOhb49ddf4/NcYDywn3oyh6aeXE80cvKZY072FOyimuigt31VE4HOxw6kqgmDG11t6wLG2SZuxHNphGtVE0uu5+xbpRm1GtUkl5tfd5qg2UkgrZrMJIW2T9IHO4o1USmDYyC826YTln1nM3R9aVgygLuI5Squ/zriunzGY72uOfD1OVJPEOxd1IZMqsZTmnIu+pqoJ5xSWMBZu3TWwpx6YqkoOp2wjkux2nBp/+VaauNOnLP7F+s1sL96ItkstXrCqokQFK2evHz50tWqJ4JrpJ4c783U0MjJdcFFqSY5aNVEV3rlVIG1qokFUU2A0dLFYNVES9JaNRGwrQsYZ5rYx8sFFwEsVk2AVDnh2TRRTYD5YougjlW2WcoIW7x0ZytEhGNPpPNVKTcT1YRrD6hii5MMXS7UNXEq1gTjYCH5j+4y4L2uy1XjKq7/qr/zy/icx3qdV/09lq5ZlFOo9iEMuCdV4zG2NVZmwCStMC1JIVlpD9nWlbN3OeecnhQahiG2y7n2uaScWG39LnEnsk4gfdQ+6gkwtT0DdtIZISuyTWfPBGz1BNhORnLfXwqMt9YLdlFPaiZgW1rh64dGTq4BdiUmNTft999/X6Wa6Eqvc6qJgBswy9Il28TSJTM3S2JOgLytSzJ2ySzTzZs3Y4Ovq/RyxzKnmkiHI7B8yNyZ8T7yXDpI2R8FtUTOZVkVrOrI/Np73wXVxLmptUIeE+VE1BMQQQlkxow1CRe980CwoaHh+kLf+/Q8ZgdEUE8wJteI7Q62bc2EoHASDiEkoQ2LbZy2acnTnK2L21SoyR45FsgXZeS2ndWTJXEnuX6GX0sfBdSpJ0JM+HfRNmhRUQRCSIBpcPyrV6/co0ePonqSg1UqgMcDbO3S0NauEpp68mWhkZMvDIdWTYCxIeKZk1KRJmnoeGZGVBOdzvDevXt49+7dJJDvzp07ScwJsFVMPn78mBRc5IxdPMO0q2pSijeRAHj2IZeKLUoHySmBtVpiWRPk0blUNcmlFA7v59xojxAlRCsnop6UAlOTGdHx7Q7TyDtjVrYtbWnLxS8HhAvn0+2Ec9vU5bEoIyjezZgcWcl+rJ5AtW3ymMtamGtDeV955DZUTxqxVVc+qFZOlsSdAPXqCTCqJFo9AVJbl0zQcX+n7c/Atm8FxrhOYCQrVvynTCrKJOPz589dST1hsLVrLq3wJceeNBwpGjk5clykagJMG4JnxuxFSTXR8q1WTUqB8ACSQHhRTWQGh2d1Spm6pDGWx1KMiXPO7aOalOJNJHUw+5CtAHgr8B0Z1SQXzGlZGOQ8PKPIgaRc2wRBOaH4kmiv8N7HlJ4hi1cfbGAxSxdwMXVNGhoargb73rtWWzA+dQ4hXk3UExgTI8jYu7qui5Mkqh1L2j0dc8cEZamKYrXRVnD8nHKSiztxrl49ESuyQPo03deJesIKilZPZL30qRxzIo8yWSjqCVCOE7UmI3OB8Rr7qCeC2vFOIyjXB42cfIaorWtizUhwQwHUqybASEx0Q/XNN9/E55ZqIhDVREhJrWrCjbGeTbLqnGjVpFS9F5iqJoAdbyKdjaWcyOtcumDdYSI/0xc7Nt3Z0syhMx6TQYH3PsnSBZq55HWOYk1CJ5fMhIaP5Rq5aGhooHYgtmVc90RIiiMFFyruTZ6TotJ77/u+77vNZiM1lpwFna1QkZFFKkquGK62e9XEnVh9iGCJegKMsZOfPn1yteqJ9Jli69LqCTD2uzJJyOoJV4wPnzOrngh0YDzjULEnzdr1+aKRky8AuRv4kKqJlnNZNRE8fvw4OZeoJq9fv3aHUE2kKjw32EJKJHWwpZrI61rVxDk73gRAopoIcZHnKMzIWZ2klfoyFwRPmWoSYqKrwTtl5xqGQdIFnwBIiAlGr3eP7YxnR+feS+3g49vSlrYc37Iv1Lmccy6JPXGjXSvau0TJ7bpuNQxDbI+cERgPmihRbZ+pLHMMX87KNVeIEUE9cYScepJTTnZVTwTy/ZbUEwBJ/EkurfC7d+8c27uAcZKQE9TUqCeCXGC8LsrI1i49KQrUZRDdBU09uR5o5OSIsYula59q8LqB0KmDa1QTIA2C/+abb/DixQsHjGkIrWB3wSFUE2msdTA8cHjVRDonVk5kv1rVRI617AXymjtd/agrJBOiBWKz2cRAVApGlc4/Dgi4GJpzrg/+8EmsiVwP1Ta41IFPQ0PDxWLpPa3vb6vuSSALztFkCUg5sdojVlC6rosWU64aLxCSYmUwVG1nbFtLKsoS9QRI4050Nq991ROG1OvSk3G3bt2KfWKtegKkk4FAqp5INk1OYAOkjoh//vOf0TGh657kkFNPnhmTpMConuQC42utXUAjKNcBjZx85sipJo8fP148QqxRTXKB8Fo1AbYNn6gmb968cZZqwthFNeGCixJIqGXy09NT7KuaWMoJd1QwZuJ0jv2a2Tzr0XsfbV1U/Vi2m6pJLgjVjbVNEtUEQLR1yeCjkY2GhgYLum1whnoCqhqPNHNXUu+El5J60nUdcrYuqDazRkVBpXrC7Xwu7qTUn8g2OUYTFemrWD2RvkzXOpEJuTn1RHD37t1EPZFJQJ2YBhjVE9lHJh3nKsbzWEFPcDIuUz1pOH40cnK8OJhqUgOdoWtf1eT58+eupJrIbAyDVZNwTYl6YqkmdL0AysHwN27cgAQXamvXIVQT7riAaUwJd1oInaRl7Sr5oOWRZwZBnagcJ4MAUU5kxrHrup6sW4mdy1EQqsSnuEKGrjlljwcobWlLW673sgtydU/CyjgB4oigOAqOD4uouD23S2RXdc6NqjFg1zzhjIZzKopz27ZZqyfyuSwlZb1eT/oDHYNYUk/4GLYbWwHxQN7WJX1hTj0BbPeCpZ68fv3asXqikVNPctAlCPQ4QwjKs4x6ImjqyeePRk4+Y8gNq2/kY1FNgG0DaM3ScJzJ+/fvk+2smnAQIKsmzrmk4KLAUk2YlCxRTYB89WDp3LjTUySmGBBvqSVMXmTf0PnHDpmed5I+WAJKQ+eeEBPnnKgok/SdCHEmKGToOvRgpqGh4TixD6mh9kDaKFE9EmsXxsKMnNZclN0V2brixMkwDEnWrvgmBiGx7LLU1ibtcGib43adddFSTywlndX0ucyPgpx6Is+5f+MJOEmdXyIm8lpP/mn1xIJsm1NPOK3wEvXEAqsnh0or3HD8aOTkOHGpI7slqsnvv//urCwcf/75p8upJgKRha2K8GLpyjWcuoHVqokUpSoFw+vgQpmdkk5CCl4B+RkuLcdr65aVOrhUdXiJWgLVqWKciQS/FnAgPFeDR2qTSOwTYaAQZyeFrAFwRIToLY8LcwOlQy4N0++7ocGAC/+PmLkrgNOaTzJ31Vi7vPcyCZO0fUJKeMJGPU7aWNluVYYH5uNOuD/IZW8E8jWzuG/JqSdc5wTI27pYPeH3ZmsXT/rxZKDgzZs3jtWTHFg9Aco1zizk1JOl2CVzV1NPjheNnHwm0HJmTjVZOvPwf//3f05LsYI//vjD6eA3K0OXWLokoM5STXLZubgBlYa1pJp8+vTJOZfGlzBKqsnp6elsZhU+l54l43XWa64Kr1/LrJ7uIC21RCssIFJC1eATYsKqiSPLhKMZShocxDiToJw4jEGmk0HoZRKCYyIMV/1Zj2Fp30lbSov+b4gNlZYYewKqfeKCvQuk8CKkQBf1xBFBGYZBHqOKrDMbAmPbiUzSEa6HAiRWLufcVD2R52LlXa/XZtyJI5QIC2NOPblx40YSUynbLPXk9u3biSV6bhLQUk90YLylnpSKMop68u9//7tKPXn27Jm5PhcYL9jH3t5wPGjk5PhwoTeWDjCbqwbPqLVzlVQTwa6qyYcPH1ytasINt5WSkVUT7jSWqiahY0rWSYfHr3UBRl10UQdmzuXmZzWFn/d9n6TshCp4RsHvJ46CUKFiTZAGwUeVBuNM6GQA0tDQ0CCgNsLp19LGEMmIxESSczjnJlXjEYoysr3LUk8AcDsKGIQkp1BbxRj7vjfVEyu1sI470d9LjrBY6gn3V6yezAXFc3+YC4yvVU+AcVLRqlE2p55YbgsmKHPqSW1g/IHqnjQcARo5+QyRu0FrVBOua8KqiRCTXGElq64JgIlqwoF7gl1VE9mmVRNZX1JNAGQD4IFp4DufV7BUOdHBlXNFF62qxtwB69omsk3sXBizbUVVxI1VmCeFzzBaK5KaJuMl4mBkhMlNW9rSluNaLgLOuSRGDqT2UlD8JHMXlHrinOuHYYj2Lkn8IRZUSz0BTeJYMSiliSJus50b1ROx5eo2X9QT9dkTWN9PTj1h5Po0Sz0BtqRE+sql6olMGgJpxXigXj0B7LonOTfGIfDDDz+0wPjPAI2cHBd26hX4RmRiMlfb5JmSTUuqCUMam//93/81/aXSUFmB8AKdPrhWNeFzOOfMWSKeWbpx40Yys6SlcuksrCBFDd3BaNXEWpcLimcVBZgWXcypJbJdXxKIlGjVxKmA05CZK+nwoarBuzCrCUVMdq1rchmDn4aGhsNg3/vbut8pc5escyDlJLQ53B6tMGYSPHFjXSadvSu2e2JD5XaRyQaMNlVbuSyLrbTlOUUll1qYriNBLp2wXs/HcL918+ZNOFcOimc3gaTbl32stMJAOjlopfRfqp7UVowP1z15Px6jWIHxNfXbGq4nGjn5QvD9999PpFEtndaoJjk7l6gm3EDl0gezpWupasIzQUDaEFvFFtnaZVWEl/2tWSunwNtKqkkpaJJVFOnYoGbucikvdcfIM4TSkbJq4qjImfc+dvbDMEwCTZ2qayLnk2vC1JbR0NDQUAXVbnCTKk9EPeE2K4k58d6vhmFI0gtTu5VVT6zJHmDePisXyPEnORU8V5RRoDM+5tIJW6nrBdx3cVA8qynO2RN2Qky0enLnzh28f/8+TgZa6gkHxgPTMgB6ErJU9wSojz3ZNTAeaPauzwGNnBwPkhtxF6lxH9VkKXhG5OTkJL6XqCZ///13dtZFqya5uiZzqok8z9U4mbNxsYpi+X319TNR0VlZeJ3syjNt8loG+mIH0CQERAaEqGjCwufggPhAAnk2chJr4sIMJFQNAVXXxFRNsEc8lAxO2tKWtly/5VBQ5+MJkNhmkRV10nZRjabVMAxiRY3xcZzAg9tHF960ZKUtFcFFpg13ATo4XisnVq2sknoCzFeNv3nzZjIJN2d11uoJkCooVsxJriAyME46yiQkx5mKtYvVkz/++MPM9Ml4+vRpcfsStMD4641GTq45am7AmlgTLakuUU0E0kgBwP/8z/8AGL2plmoi0A2gpZoAaVEpIA3+Y9XEuVHulpk0nnWSToDX6VksKz89b+fCW3odv9bZufgatc9Zd6C56sZMZEQ14YKLLmToGoZBiEeimrixfgA/xk4eaZxJVE3o2q9scNPQ0HD52OWet9oAKtzKbUyseSKxJy4typgUjKX2LKonbizK6JwqHCvEg9tQKIssF22EIi3cjnMbrtt2qyijbGcywspJTj3hPquknli1vG7evGkmiWH1BEgn/1g9kfUyaajVk5q0wpZ6wsipJ7/88kty3M8//+ye0UTqEmtXU0+uNxo5OULsq5rM4dmzZ0XJdEmRJJ4t+X/+n/8HQKqaWN5UQc7SBUxVE2lQP378GGeCgHlbl6A0AyWQToE7Et7GZCWnnOjZtFx2LgCToEvZt5QCk9erDjgqJghxJtLBi2e767pV13Ux0NRRIDzGSs3JeeWrbkSjoaFhH+g2JDy6sE5g1T2JFeNFQZE2TALjYVhShZAo4mG2pSiQFm67c+25bvutvkH6EK2czMU6zvVd3NflsnXJZ5d+lCf9cvEnJdVkLjAesNUTYBp7ooPjD6meNFxfNHJyHNhpxJdTTZYGic01Blo1OT09jc//3//3/wWQqiYCVk2+/vprvH792tUGwgNl1UQaYGBabFGvp+uevLbIiJ7ZssgKMM3KopWTmuxcTEZ4X9lPExWeAUSIMZHUwZL1RqcPDj7tZPYxLCvaVzp1mX3kTptnPKvAA5G2tKUtn9+yKygw3oUn8hiTeXD7hTH+JLZhop64UWFJMndROvVEcXZubEutQHi5KG6btapttek1WRtLfUypIKOcw6p7wslfeF/p+7TVGUj70lL1eGCrnrx9+9axegIsC4xncNX4HLR6sg+atev6opGTI8Oh09rVWLp0Y6AtXTnoWibAVjURS1cJuVkZtnRZqolsY8UEyNu6BCyHd10XXwN2EGJOhncE2Z87otrsXHKcXDLPusnx0hFKpyodK88IIhAUpFlvYsFFhGw3CLOOUBm6MKYQFtVlopqE7/RSBi4NDQ3XA4cgNkJSZAk23CT2BEYKdI494QmZ0IbFrF2WeiKERFIDM1mRx5pJJY4pzNW70q8tdd5S6Lk/Oj8/T/qsuaD4nK3LOZcUZtSKyVzNE4FlzQbswHhdlJHB4wue8ATSCdOStUvQrF2fHxo5uabIpQ/OQW5ovsmBqWoyZ+nSjQiwVU3E0iV4+fKle/To0STWRCrCM6Qh1J5XAZMS56bZSD59+mT6btV1T17zOiubCm+zlBPZnzuimhonciiTlTnVRHeQdA4db5L4tTFVTHTq4KRDl/M75xzPcOKAuEiis8+A6aKWq8QxXvdV/x7H8B0c8/d0eR8vrXvinHOknCRtmSrEyMk8ONugKMdRPZFzy/nljTUhAdI22LJvyYVbakltvas5u7Dua+aC4oGpcyBXnJGPYZIik4CinljphK3JROnbrcD4XFHG2tTCtepJzeRrw/VEIydXj3gTHkI14RmEXW5c7f8sNSBi6RJYGbqANEsXkK8Iz8fMFV20FBMtbc/FnXCAvL5mi6wICakJhHdumhefVJXJjBzP2iH8JzRRgZoJxJjRy7kQBA/Dr60UE7Z0rRzVGOCOPLxv8p1c1eDnCAdWi3Co7+0yvuvLuO7rhOv62x3zZ9bvJU8xzveYVeMdtV/SpnHsSdd1UQGWzF3DMHS6zbQICa8v2Wxlu7xkpVw/59eyL6snztlZIYFpULyoJ7xOkAuKB6a2rlu3bk0s0lpBqQmMB8Z+nWHVNqspygjYE5+CfdIK12Cpbbnh4tHIyTXEvj7KpTc6NyYCy9IFbLN05TJ0iWpSsnRx/vW59MFWIDyAiQ8318DzMTyDZXUYEl+y2WzMYEdjpi3rSeYOECoAk7fpnPxu2+uCAuK7YRgS1cR7vwodeiQk3LG7dKax55lGup54XfK160FFQ0NDwy6g9iS2MSBywvFzUEVkqf2SNi7Gnuiq8QiJQrhdI5ICKEIyl6BErldPROWe6yrx1jognQhzbhoUv0Q9AbaTcmdnZ5O+ses6p1MJS58q/S5buwRWf61rnuRiTyRrV87eVZr81K6OZ8+exedLrF0t7uR6YnXVF9Cwxa6qySEtXU+ePMGvv/4KYDujoRuOUBE+WWdZuoBtY/Xq1avZa2P15P379xNCIrM8Hz9+TPYHord2opgAsYEGEAPfcX5+HrfzOtU5CEmJCog+N+0PIHZK8bXM0AUCg2EYXLB96SwwsdPTnaMc1/d9DCAN/xGdXrgD0A3DEAuSIY0nSWYYQXVNuq7javLcgcfPuq+a10hNQ8PniUMo/aqt4TYoxtFJemEEe5cb6zSdO4qfc86tqW3bhOMH7z0XYgxv61zXdX6z2biu63zY7qWt7brOYxvP50O8ipcDZT/vPfq+9+Ga4zH0PM7Ih2MQltjGrlaruF6wXq+d916swjg/P8dqtYo7nJ6eJvvfuHEDnz59csMw4PT0VPo9f/Pmzbhf13VuGAYPbCf2vPf4+PGju3nzZjxRsHZ5732yvyCQlGTd119/jWEYZELS//XXX+7x48f++fPn7tGjR8m+f/75p/vmm288sJ3w/Mc//lH8AwVr195/stq4k/C7HDbot2FnNOXkM0WtpYu9nb/++mtxJMm1TXa1dIk/lUlGLo0wB8JzYN9cILy81rYufl2qcWLFl1jFFuW1WLYk7kRe5zK7yD4gVcTaxoQFqe3B9X3vRDWh2cLeey+pgxNLF1TMiXTiCOQmfOc8yxg70X2WhoaGzxOHaBu47om0PaEtkkkTSzmZtGkhRXoMjhdFeBiGGHtC5wcAEGFJbLOyTa5Lp4AvVYqX70arJKy883dYSr7CsJK56MB4K5U+F2EExkKMbO2SqvGyD6snczVP+Bp3VU9Wq1W1tUtPsAIt7uRzRSMnV4vFo7eSRLk0hXAJopqIpUtn2rBQY+licCA8W7qAacyJztQF5APhuTiVc27SmCfSQAD7gK3Ujksle529y0pJGXbN1j/hbTKryBm6QqdrVYNfaVLi0gxduhr8RDVp5KKhoeEioYmKG61eUT0J7VOSuQtjauG4ULr0JPbEkcWL2s6oVkPZajVZ4W1y2VYWxtrAeFknk19c/8SqgQLkbV06rbCA+0D9nUs/ypN90tfuGhgvBEb6fqtivMAq3lxCqczBRVi7WuzJ8aDZuo4AF2np0pB4k6WWLsbJyUm8gUuWrlDbBKG2Ce7fv4+3b99OcqkLePZGZnh0RXh5LpYuwA6EF0sXsG3Iu64zbV0fPnxwhLhdF8VywWYFsms5sn6xbUs6LUpXCbJiIcyAQc/SdV3HFi7eJtllsNlsnMSHSKzJMAxSBb53zsWOmzpwnnWMM4vSccuMYjhn8v6CRlQaGhr2Qa6fEzuNrn8i7Rsoc5en6vCgoozOuXNu3wD0XddthmHoQnssbVsy0eOc86HtFxsXAHjetnW/+mRbsD5FW9hqtYL33rGdK1izxLalXwOA22w2IHtYxMnJSbSAnZ+fy3OcnJzEvozXnZ2dwXuP09NT6Rc9sO0nvff49OmTu3HjBtiqFWxdcV3ofz0AqRjvh2GIFq979+7h9evXuH//Pl69euUePHjgh2Ewf9PHjx/j+fPnALbqibVfztr15MkT/PLLLwAOZ+1quH5oysk1Qi37Z5nTml0Q1Fq6QqzJZDsXXty1tonMzugiUAJt6eIKuLlAeGBLULStS4gGKym5Ilh8XK1Sogsw0u5xhg1GJi7Ov8/HyjY5BxGVmHJTbA9u9GQn2W2cnaErpg8WYiLXpZWTpqA0NDQcArpNySgnAFlYMRZkZGIySfbht2mGkxTpMgHjSB2WeifjJY1qtVU5nlUR2TZXmDEXJG9tTy6EoLdb6omsF1g2ZiswXib+9PsD00Q0lnrCqLF2AVhk7dJjkVLNE8EhrV1NPTkONHJytTjKGQFt6cpBVBOJN1lS20QFwifbLUsXKyhSZEpbuoCxQbZsXaKGWI08KyWcNhiUFnIuQ1euACNgpw6GkalLjsVIFhwRl2jpcmRbQAiCd85JcbJodwgzi0mnjeDnxpScyOVeWOP8pZOd0gCtdmlo+AzBbU8kJ0JQnKrhBGXtkrbPjapKog6LtUvaUmmDVUr2ie1W1zyRdXzRTFa4X9B9hO5H5H1FdWdwlXirv7px40aRmDjnTFuXpBKW50A6IcgWrxxqrV2PHz8+iLVrKQ6RtasRlKtHIydXjENZuubiTazZBsGTJ0+q35ctXQJLNZmrbaLBXlee2ZEGVCsouvAUn8siLLn0jJZSAtgzYJaiUtqfgyZrYk7kWA7UpExgApkFTFQT6bSD93pSDZ46da6knJASPfA9xEA6N7C+iHNfh+UQuOrP0Ja2HGrJ/behJmKk3RqGIdpX3ZgePcadSOyJKMQYA+ujguK2b+CCJQvhdbZNtlRwOQdQn07Y6kN4vWzTar4VM2kFxcui+1iueSKuAyuW06kfJFi7AMzXPJkDF2Vk9YQVk++++y6u5zHJL7/84nKxJyVnSMP1RiMn1wSHsHTV1DfhokhAnaVLkJN0gfJsi5ASK+ZEngPTzCNMQri2iRAWbsRlFoobdW3rytU5qbF0sdLi3LQAozqPyxEV58Z4FF08TPzTTgWKip0BwEnXdXEG0Y0WCJlpZNVEOrHYWdM1mAOHhoaGhkNCEZWkHQS1UaCq8VBp0mVCBqH9C20fF6TtpL4VyN5FbSuQISTOOZ3RKyEr0tbLueV5rbWL1ZRSna0aWxdQb+0C0gk/JikXbe3K4bfffovb5zKHPjMmWw+dtaupJ1eLRk6uIXYJhNfIxZuUAuEZlqUL2GbpCoHwLgTCO1FNZNaFZ3a0pUvP3mhvrOyTS59YSh8M5Bt5nrmyiEZt0UU5ny7AKPvJ52NVhWfvZB1CZ9h1XXwvSR/s3DRDF7ZqycTSRdtFLUkICn/lhyYkrjBj2pa2tOXzWg7VZtBjQkwwFmTsXVCEhYzIpAxN1ExiT3RaYWlbYRASbpO5rXbOTZRui4jUWrt0JkgB196y+quTk5PZvs45u5/UxRhzFeOv2tq1xNFRi6UFGRtBuTo0cvIFopSeT2DFm9RaunKwGjSdvhCYpjv8+PHjRKouzQjlAuEZp6enSepGvd3KR5/brpUU6cBUpfckO1emlklcJ89zsSaUcSvGmziyNyCTPhghziR0vM65aYauYxqsNDQ0XA8cor3gtojbqPBcSEpM+qEnZNw2c1fcxjWgHKUVpmyJJiGxqsjL5+RkJrxdYkfmVJNCf2PWObFsXev1utraxf2h2LqAcmC84DKsXTwhytYuDRm31DhADllWoeFq0MjJNcC+lq5nz55V3dAaNbVNBCLlSqwJMAbCl2ZZBHOWLmDbcHLjquNO5gLheZ2s17YukFrCVi8dyGgFzMuxcn26k7IIiRAV3TE6NwZuBohfOok1kQw2bG1AsDeA0geH/ZO8/1AWrkYqGhoargqZtkjaqWhldalqzBXjk5onztlZu8LzpI3l1O6iqOQKMmqyooPnuQaK1WewCq+Sr2Qny3KKvw6Ml3UC7iP1RJ41CSjbLtPapa3ktXgWrF081rmIgoxNPbkaNHJyzXBoSxdXZK1tJCSIzbJ0AYiWLmAMhC9ZukQ14QZfsoromR1dYMqqipt7HT7vrK0rt86aBcs9Z3VEOirdiQkpAaYZu8J3BRixJpLHHzSDyHEmQlbC89hBh06afdxRNZH3LMG5/WZG29KWtnw5yx5wzqXqCcaJnxhr5yh9uigoLs1YGIsyMkFxzrlhGDghCKvZCUlxbppZ0SIrNVXiSxXi9RfAE2qW8m9Vkde2Zs5qKa8FVsr+pdYuC0usXRZ03IlYu3jMsi+WWrsargaNnHwGuEgJU7yhLMMKltQ24dkWrm3CszOAnc2La5sAI+mw0glblq5c4+6cc6XOgV/PdTpW1WC2a0nnR52dafMCxirFDBVr0kmH7KjoIpS1ASreJHy3pmoS3vCiBhsNDQ1fGPYlNfRcSMQk3s6NmbukzePCsyfSTjI5ockeS83OxpRw285xKEAaYwKVFEWes2rCQfDSF8l63WexhUug+yfu99hJYG0/lLXr7du3MZ50F2tX3/fxfWqtXbti30ndpp5cPho5uUYo3WAlOZMtXaV4k1IwfCnThrZ0zQXCW5XhedbGsnSVZoG0rcttR+LRumXZuqy0jVpul04DGRtXjdeYOz+L0IRrTawDHGeCkLEmBHKKasKpgSeWBiYmpLJoO1ecNcS0P2poaGi4EoS2iNsm3WaZ6rG2tko76JzrRT3x3ndhUJwsXJxRZ+rSqjeAJJ6wpKDzcyYUpUB4a7Ls5ORkoviH/ZzOVKkn6A5l7crBqmMG7J61q4SauBMZC7W4k+uNRk6OHFchQf7xxx8uF29SY+nSx1geVW3p4kaQLV252ib7BsIzpEOwbF38ek49AdJOy/ItW50aZ+ziomAC7303DIMZBE+PsUMmgpLEmoQlUU00KXE7zna2pS1tacu+S64tAsWeICgoGFMFc5uniUkkKNJ+kgodAUovzJNF1iQTK+I8yaRVlVI/ofseKOxi6wKmfeBSaxe/1tau2riThw8fTq5rztp1yLiTGjRr1/GjkZPPEDoYnsHezf/7v/+Lz0uNg2XpqoHVgC21dHHhKMCWr3n/XWxdepvVYeQ6GOnYREmx9rM6Lu1bZvJC210gJTEFsKNAeK4G78Z4E23p6miZqCYSc2INDhoaGhouE9wWkZWG2ywHatOcylYo7SDI3uW9X202Gy7K2MuED0alOml7C9kUs1kYuXaJXLNl7RLSoeubCBGRdQLpj7gul4aVRt+55dYucStYiol2PABpHy/WLpmw5LiTyYELcKiUws3adb3QyMk1Qe7G2ke6/Pe//73z9ZTiTSyZ96IsXcDYCHMaRbZ0aVuXVY3XsnTlap1whyPXwHVN5CCr8rts1kUYad+4kAUhyfMvxETbGIZhkFonYmUQMjOpBh+u8doREmu21VqO+dr2Wa4SV3ltl/kdXfVvdVXf87H97/i9HaknGDNuxayFCCREt4lhWfV933vv+67rYp0n57aqNFS7a2VT1OuBNLEJKGC+xuYFTJV5WZezdXHqe+7XALjz8/NJtko+vsbaxa+5/wXSemS5lML6mgHb2rVr3Mkhg+Ibjh+NnHwGqI03WQpdKIkbFcGjR48mhReBMUuXpYZclqWrVg7fpdZJydIF6qh4H01o5BixETiXpg/GmKmrYzsXxhSaOsd/rI4sFgaMHbGk0QS2T5KZoMsYWF/mgO+Yr20fHPN3fyzf7bH8jtfte76K95y7FsomKOudC9YuhNgTSq0+sbjSuhiDJ8Hx4RxOwG1wrghjYcIJzqX1rWQ99xWWIl+ydS3pxwS7Wruk7+Vja+NOBJateymWVIrPIRd3wpO8zdp13Gjk5AvCLsHwlqVLx5tYOJSli18vtXQBF2vr4gD5nKWLM3gpspPMxEkwpqQPRjpD2PV93202G87QNQmGB6XPdGMl5cnMYFguZEDW0NDQsC+Mtslqw7hqfJy0gYrDQ8ja5UalhbMexvaR22C2elFR3MSqW2r35ZqtRCpChrjGCa8j1X4SDzlHSna1dgG2a2Fp3InASikMIMad7BMUr/Hs2TMAy+NOGo4bq6u+gIZ5LPFKGsUX47ZaWVQHw0tDIg3LUkvXu3fv3N27d7OWrg8fPgDYNo63bt0SDyyAbePKSkmYBYrnkMbXOeekcT4/P59cF0vihNjQO+ew2WxiB6HXSWdBKYGTjsiaQaPj43XozC+hA54oJl3XieWgG4ZBiEbvnOvZuiCzgsMwcNVknaErqiZyLfv6ZxuhaWhomIP3/hCncc45PpEQE4+gnjBB8d5PCjNi21aeB5KyDm3kJrSzse313kuNKu+9x2azcV3Xeeec67rOe+/jZ5JtoqZ0XefX67UkOPG8j34ObIlH3/fJF7Rer533Hnr9yckJvPdO+ja5Du89VqsVvPc4Pz/HMAxx/enpKTz9ADdv3sQwDDg7O3PDMODmzZtxc9d1bhiG5D3D9xHXhZTCfhgG3L17F2/evMG9e/fw+vVrd//+fT8MAx48eIBhGMwf8fHjx3j+/Hn2Rw5xr7N/mKdPn+Lnn3/Gzz//7J4+fXqQP1jD8aEpJ18ockFmf/zxhznqzFm6BCU5l0kJe1cB29IlzwWlwovAOBt0dnbmzs/PRXFw2p8LLLN11QbFc50TkOSvA+d1QLxV20QWCYR3lD4YWxJiBX0mli41OxgJjzzSNV259aWhoeHzxT5tjNHWxOaMJpi6bit5xNTCTtV+krZRKscj2LvcqJwk6rKueaID3sObmqqJqCnI9AOWVbiUUriklAB2RkpgmbWLFRTudwVWIUZWUAS5uJNjQ7N2XQ80cnKN8eOPP7pSvEkJ7OXcNY0fgBhvAozZOqx4E27MPnz44LjB08F32vcKlAsv8nZGqWGfs3XVxJvorC1aSdEdFVu4VHBlDKZnBcVRrIkzMnTJQkrKahgGUU40MUksEo1gNDQ0XAdw2xUe42RLaMiEnKxCwPskLs97f9J1ndhie1o6730Xsnc5WbjmidWGy6NYsuRarQkptvauVqts/8J9jFi75gLkNXaxdlmERNusuc+uTSks5QU46F3Ak506trWEJUHxu46NGo4DjZx8xqgNhud4E7F0/fnnn86KN3n8+DGA5fEmAmsWhsmIEJVPnz45PYK2Ci/ydougANOGnBv8XJVeneLR8g6XvMY6zSQw+pe1BUzXNpEgeJBlQYiJywR86g6XZgXjTCMHl9L7t6UtbWnLUS4CabvIggWEjIZuWjXeTBgyDEMkKBIYT8Hxzrkxw6JMEnFbKe23LtYoTWmpGC8/5zgTjjvh/kb3YTo7l0VauEjjXNYuYNvH8mvpe3V/rONDxQkhj7lq8TJpKVgSd6KD4rXTQ8fPPgtxJ7XYN61ww8WjkZMjx643kb5ZS8HwJeh4k6U5y2WW5e7du4mlS6cQ5kaUZ3JKjatsZ8vX6enppJIuAJyfn7u5ht9az69znQ6rJHx+XcBL9pVLFwLDli7paEGZaKgqPFsTrIrwMTuX974Ls18T5cTq/BsaGhqODbqtojbLQcXmgRQUaisn9i6QtQshkyG1u9HOxe8DYJJeuOu6rL3X6gf0c6Dc92glxVJKOIZSbM3SF5YqxZ+dnU0yXgJj3KeGTCpyH34oa1eujpqVTrjhy0EjJ58R9s1WsWu8icBqmKzCTQI9I2PZuYCyLM2vpWFmImI1/jpnvH4/K71jKVuXZeuSjsqqNiwdV3gdO0OZFQPgNpvNpBq8lcOfO1tQRXioooukmhyEkVwkuVk6q3rd3u+q8Tl/ti8Ftf/Zi14u/2OPti5aWDmJti5HyonYYWUyp+97rpESCzIGJYbPHd+YyQhn88oRESEqVmxKbUphjLGCJmpjTm7cuBHT8FvbrTTCWjXRdmxBjbVLIM6LHFar1aI/lXaH7DIGanEnx4lGTq4plhZfZK9mTcXV2qrwNfVNauNNuFKtntXRAX01MSdAOQCeLV3atsWFGWUdV/otpZCUfYCprcvwMoO8zl0IhO+3fWEX8/cjtSucuJBO2KWqSVJgDCptMONQg5KrHPBc1/e76uVz/mxfynIsuIrPS+vi5AtS5YSrxpsxesHaJRM6nXMuqRjP5MOy5gJ2hkYG9wk67kRvF+QC4XVyl5yScnp6OhtzoiF9K5D2x1ZqYYGV+r9k555LKVwTd7JLpfhS3Emzdh03Gjn5AsHB8DxTwfEm1nF61kPPisxhLt5EIA2lJTsDoyyt7VuWnYu3OWcHwAPbjkJ3FqXXNdm6OAA+dKDQnV5YL3EmzpF/Oli6YnpMGD5qKMXEhVgTOa88hktyxza4aWhoaJiDIiRh1djGGbEnPSi7IWhSx42TPRLPl2Q3BJEetnCxrctIagKgrKbz61LcSUnVB7YTbufn55NslEJCuFq8Mxp77leZmKjvO1mXU010tXjAdlBYTos5cNxJDZ49e2auXzqR23AcaHVOPkM8e/Zsr8rwgufPnzvL0mVl3xBYsydz9U24Ibx16xY+ffo0CdYDYkrh+FrsW2dnZ07iKwTsxaX1EnSI9XoNIPHsJu8V1sfX1iyX1DKRvO4WYQnbnTyGzZG0SIBnWCexIt0wDL0oI7JYHmqk/ul+e9o01kSwb82BRmoaDo2l/8n2H7w+OFCNkwlUm+aQxp70AAaMSnOuWO1J13Wx7glG5aXr+36Q82JrsXVd17m+773UKpFaJlQ014c23wMxDtF77yf1TKx6J1ZtE9kGAH3f+1DrxPxeZRvjxo0bk3U3b96M60hN8cC27/Xe4+PHj+7mzZse2Kom+hyBDCYrQ7/v79+/j1evXuHBgwd4+fKl+/rrr32u7sk333yDP//809xWwi+//OKePHnS6pt85mjKyReAmmB4jjfRlq5cMDynEH7z5k3M1iGzKCz9SiCdNfsC5BUUzRos+9bSNMIAzFkrns2S55wumFMDl6R52R9IpX+ZbZPdyD7g+r6Ps3+cPlhICeftR6h4jNG60HddZ878heex6KLMQO6yNDQcGu0/+Plin7amtFABWW7jZJKpC21h1tol6yStMCUeSVRnVrmBUTHRcSeyTy6Do1ZTeBsjF3cifdLSlMK5dVY6fpkI/Pjxo9M2Lh0bKqi1di11WPBYRILi2e0hkHHNIeJOGo4PjZx8JijdkDW5wXVVeI25QLY5aFKis3WV4k26rnMsPVsNb87SdXJyMtlWypAyZ+3iDimX097aF5TxxTnHqSrldczS5QpB8C5YEzAqJz0AyeilA+Hl2trgrqGh4bMAt2UujT2JWQ5BsSdcuNapyvE0ydP3fR9jT1TbnEySWXEnNQHynNUxV+8E2PZDbPHS2zjuxILVF0pAfK6QMYCJvUv3z4BNVEpJbxgSd2KNJf75z38uqneyBC3u5Hqi2bquGG6rkB7spsz5LgWnp6fxvazMGFzfJJel6+XLl/E1B8MLePbk7t27ePfuHYDRt8qWLg2xcwUvbLJNPLQ3btzA6ekpzs/P9WebrBOcnJzEmSlrkJ6bydKv5VipBgxMCQufX6xbsl/f9/DeTyxdbowViVm6pLZJ6ECTgE5HgfBOZeeS83JtAPNLqUAjNA0NDccAdhKFts2rNk7a0zjJQ0lDJpZYJibOuX4Yhh7AhgjKgK1lDABi6mC2dfF1KbuW6/ver9frZD0/l/7Dex8tYHyunNVLLFzn5+eiisN7H88n1udhGOC9x+npqazzQGrtktdhYtCLtUsg6+X1nTt3oG1aIeGNv3fvHl6/fg0gxp2Y1qvgwPDBkeGfP3/uHj9+HPf93//932i7DnEnk/MstXaFgtXNCnaN0JSTawgJ8KqpgLpvfZMcRNLVWbrE0iWzKZypS6snWkKW/OpWgJ4uwCjxJnq/XI0TUUrExiWzTrnZq5yCouxdpWMm2VskgHKz2STKSahOzHVNIiEJlY1zsSZZ1QQ4TIauhoaGhmOA1TZRGxXj9kA1ohDUE2lPmaiIVVbaWwmM18oJ27w4CN6qWZVTSrTdy6p3Yn1mVvlLVuUlKYUZHBCvCzKKSmKpJuYMX4CMBYAxpTCwW1A8wyrGKDhEjG3DcaGRk88QS2/UuXiTx48fx3iTXSrDf/XVV/F5qcFjWAHxlp3LOee4vomucSKzSxacSyq/RxgdhWNCojsg3pELLqrtiS2AiQmoEFjXdb3k5JeOVDpRUVGcUREelPdfzk0fsxGNhoaGzw0yRuY2LyrRqo1MUrF779nqJXF7XDG+C23zJK2wKCkMlbFxgpq4k9xEWSAexexdGlZK4RIx0cjVHCtB9/9cKT4Xd2K5M4B8zbU5iHOkxZ1cfzRb1xeEJ0+e4Ndff52sn4s3mQMHwwvevXvnxNLF6slcznS2c0ngHpOU4J1NjifZOoFk5rKsXtreJcGMQlhkmyYf2trlnIudlu6YNDFhtUQWCYQfhkE6R65fksSa0OskRz8CucFo6YrXsGvGnEZmGhoajhXcrklbRTbZLmST6rBVlmczdwGYZO7irIcYSUq0bQHwoU3Xjaxk9ppk5uIsXsBW1dfWrfV67W7cuBH34c/Kmb1OT0/N7F2We8BaF+JPJlYv8csB2/56GAaJEfXee3z48MHdunXLY/sluWEYzMxdkzfEdnLzwYMH5rZ//vOf+O9//+u++eYbz9au1Wrl1uu1ae16+vSp//nnn63TVaPFnRwnmnLyGUHHmzx9+jQbDJ+LN5HnNVXhWbIFppYuRkk9AdKZGisPOxeRqm18BSyHl4Lh9bpSMDwwBkby+lx2Lp5xE5Iidi7nXNf3vVgRVghBnGF2b2LpYuUEW4Jiqib7ZOhqaGhoOFZQO8UKcdIOhgmbqJyIWoIxlbCo0knmLlGjg9W2iyfruqTeCRfVBTDpB6R/sNQQAWeH5MyRpWPkw4pTgNeX+kFBrv4JYFuqtYpiZdy0+nyr3olAlyOYs5ELrKxdDZ8nGjm5puB4k1oJs/bG3jXeBJhKu0xKBJZ6EuqbmO8rZEWyjeSsWqWGWeqZWLL7kpgTTi+cO4a3G5WGdSfK/mhODxw7USIosj7WNJGZQjofgJahaxc04tbQcP3AbR5U7AmoanxQpmWCh2NOksxdnooyglQTWXSmLudctugiMFq65PUc8SjtV8rglSMc0i9K/2nZuwDbSi2wbNhSHgAYY0u5GKMFPcH54sULs5YakLd27Rp30ooxXi80W9cXjj/++MOJrWufeBONYOlyQk64IQPGYPiQQhjAqJJY2bq0ncs5u/iic44bal4djxW7FxBrqSTXrjNuSWYuWWdZu4CxKKM+HqFjYoICSn2JsQON1oOu6044jbBL8/KvHPminXMHy9DVBt/zaN9RQ8NxINiaQtM3tn1hxSQ9OzLWLpkQokyJvXNuAyDJ3EUNe2JdkgKMYkWSdWzpWq1W8NuijHF/fbz+fFLA0SqyyOAMXmz1CtXk5fXkBGLnChODyfbbt29Lv22+8Z07dybXtEsxRsY///lPbDYbAGnWru+++860pDd8vmjKyReC3GzDvvEmAlFMSjnPcwUYNXIKioYVIA/kM5doSD55XkDB7/xaUKgUP1mvgidjhi7pOIdh6LDt/IRwTAI3RTWRGT/JKoNROTEzdNWqAE0VaGhouK7gdovaLz35E7MgOhV74pyL2RC5jQ1phWPmLgFVhE8sXgLdF1h1saRvqUjEEm1fpe+gtr8D7D7TytYFTO1crJrwc44pLUEHxedqp+1b78QKiq/JbNpwXGjk5Ijxn//8Z3KTamlSbkC5IWsydUnVVcbSeBOB+EpZztWNlaWecKpCSSEMlCXmpcUXS6iJMZnbznK+tY+OR8EYVOlcsA147/uu6yTPvnSO0WpAZCXm5Jdq8EjtXGzrulCWsSvxaUtb2vJlLpcAF97HhSfR3uUocxe2tq1o7UIgJTr2hDN3uRB/AsrcBYxxJQLd9lvp5hkyOcZkxZgsi/vq460Cwwy9Tb+WwozWsY5+NC6QbFmyrQnJXOZOYIw3EUeGWLtKdvJQ72SCEBSfO6zhGqORky8QuRsdmI83efjwIYAx7kRn6WJ89dVXE6Ji1TrJHW/5Y2sC/kr75gLia+JOBJUe4nEaLwAhO5ejDFsu2LQwxpNMLAcUyJnUNeHzWoOAazzQaGho+IxwWcSH1knzyPEnkkBkJZM/gJkRcUVKdgegC+22U+eNb6s/L6skKPQVc68Z3G/NTb7VBsbL81ysiYVc3Aln3RRwUPzXX39ddX5tL9fYJyi+xZ1cHzRy8plCZ+paekNLvIlGTZ2TkrVLqycCSz0BkJ3ZYdRk6sqREqA+U5dVUEvvAyDJ0MXPeUbPq2rwjuxcXdcllq6wTTzTvQvV5BGUEzov0OqaNDQ0fEFgQmK8lrYyFmSU9hahdpQja5cbs3oldaREOXHOTeqeyHNgmtFRwHWycvsIZhR8TYwmmMtmWcrWJW/Ar61aZCWLtrgoZOLywYMHk8yegpy1S8BZRdnxkbOpN3w+aAHx1xA5/+QuxRdzwfCCXYLhAUyC4e/cuYP379+b+378+NExOdHQjeXp6emkdom1DhizdFEq4WR7pWIysW8JLM+xrOu6LtZOwZj1peu6ruv7vhuGIUlzCVW5OHSgUtMkISZd17kQ9O6cc/DeQx4PjUZ0GhoaLgKHbq9CG+ioLXShrYw2WlBWRKTqtLS756FNXgFYi42WA+MBOAl4997LRJSXYG4gxhx6YAyOl6B4/ty5YHiGBLzLcVLvZLVaJcdJ7RMLEiyPTIA7sLVT37hxI24PQfH83MnxgbR4YNvf37lzxwPlOievXr1y9+/fP3gn9fTpU3C9k2fPnuGnn3469Ns0XCKacnKNkIs3uWjk4k0ENYoJw5J/NUHRMrNzrrrWiVSGt1IOcyrGufzzVtAiH6OONwkMV4MndKyYEPk4MewGXMFYrGBiVYgB99Ipy/NDLg0NDQ0XgUO3VVyEloLXo60rtKGinCSJRxzVlArxf5y5S9tos+19Day+hSFqvtQ+yUH6OZmEk9fn5+cx7b6sz52D4zz1trlK8SUFpSbuhMGxrrsGxesJ2lYp/vqikZMrRi7lqxUMvwRs6ZrL1DUXDC+QeBONUm5zq84Jo6SYWAHw3PhyAyzLnORNmGTqkswouSBHCzrwUfYX+V+W8Jqzc8UATagO0m1tBhwIL9lmJhm6RD0J79nIRENDwxcLagO5bZSU86Kc9CHroRXblyQhcWMgvbTdndW268so1T0BRvKhs0Tqvqj2c19Exi5NTDgoXlu9ZGJyLnOXjjvhoHhgjHmdizsBllu7Wsau64Vm6/oCwPEmVmV4wfPnz7MFkRhff/01Xr16ZSog7969c5aCouucfPjwwenMHx8/fnS6vglDW7dOT0+T2icCye2eQyn2hPsD/Zo7GiYxGWtXtHh1XQfvvev73lGsyCS1ZaazjMGZGGcApcON77lrXZPwWXY9tKGhoeHKwVYmqXsCJIqykIhYNR5U90QmhYJiwvbacwDrkFWx67rOqTYd3nv0fR9rksh1yDa5thr7loY+p4aQkpyVq2TzArZExapxAmwnDuVYtndpvH//3t2+fdsDW5IyDAPu3buH169fI9Q7cQ8ePMjWOXn8+DGeP3+evcZvv/0Wv/32G3777Tf33XffeV3v5JdffnFPnjw5vJ+54UrRlJMjxg8//FC979J4kxJyxRflUecrt7AkUxerJ1paztUyEeSC4U9PT83ZpBwxqU0jzIGN1j4UMO8QZtBoto3tXH3Ipz/JGONU1hhQhi6MQfCQ95D3b7athoaGLxGZNi3G5EHZu0CZu8IE0ckwDKccGN91HWft6r33Pbfl3NZL2y/gCatcn1GbqSuXRniJWiLQ/WUuY5fuh5cGxVuWrlxQ/C6oSfDz7NmzQ71dwxWgkZNrgkOnwPvjjz/i+Wok1DmU/KWCXKYujZKcPZeJRIMb8SXEhNeJzG5J9Tq3PYNqmjiMqYO7zWaz8t6vuq5b9X0/KbgIFWuC4JUGpQ8e7c/Xy861K4G6anJ1ke957J996bUf4lyHvqaL/B6P9bcRXIf76wLAVlduMGMKd4zKibTBq2EYTt1or40EhWuehHM4XeeE35fBE1vWdsZcRsm5GBRGqV88OztzpUyYudTClqWrtriyQCY352JZG75sNFvX1eJC4k2W4M8//3QlcvLo0SO8fPmy+nx3796dZOoq7S+B8Ldu3cLHjx/jeqvGSQm5bF1AbNhdSCk82WZ1wNIB1HTOZO+KKYOdcyL9d2LnGoYhFlx0lKHLOZdki0HoMIdhSHLtc4YuBE+1G20L1df7ueEqPvOxfM/Hch2MQ1zTZX+ui3i/Y/xtdsF1+xxiRZK20ZHK7MbitaKgCDE5h4o9keKMYZsUyu27rtuIvSucXNp6AJB089nrk4xdwDaGssbqRcSmyr5k2bmCDTpm7Lpx44Zp+dIZu8JnNd/3w4cP7tatWz63n5W56+uvv8YwDOLESLZ988030Pav33//vepz64xdDdcbTTm5QuySRlGCukpZKG7durW4N5krvphDjWLCMytz2T8YMrNTW4hRr7dqm8jMkzzmguL5mJzczsHwOt99gENIH+yc6/q+7yTOxJGdAKG2CZCkEl4JkcG2E5V8/XESUC7zM5jlbGhoaDgIMm1jnNQBxZ2IgsLxftwWuzHmb+Wc60MKeAmMl/g/SHC8XEOpHhYj1/9w/8T2rVK9LoHVP0rimNwxpYxdFkrOB4k5teqdWBD7eEMDoyknR4ol8SYl/N///Z/797//DWA7A/Htt98CGDN1aUjWDI2HDx8mCsqbN28cV4cXxWQunbAuvPjx40ezzsmNGzdwdnY2WzBK4+TkBJvNRjJ3Ffet6TysY0RVyQXCY+wE42ydZNtyIdbEjcW+JHXladd1XA0+iTWRztV7r+ubXGrD3ghQQ0PDoXER9ZmwbSM9qycCIhc6a+IqtMVnVr0p7/2a7F1RPeHgd6lv0ve91LpKLkpqnuRe10DqnGjVRSsmNMHneb2lmkhg/M2bN7O/R5hcXPxjvXnzxt29ezd7XAiKd48ePYr7/Pnnn+6bb75Z/F4///yze/r0qQemcSctY9f1QVNOrg7Vo7y5eJNS4JcQE2Cb9aIEztSVC4a3MnTNwcrUpfeRTF0FJDM/1uyQ5HsH5gMGl1SLF8wFNkpwpNQ28d53UvwLW4LBGbrYxnXKli4mJ05l6dKqSfxyLiCWw1oaGhoaDo2LbKdIRZEJHh0YH2NPnErpDlJQRGkJSyeWXeec22w2jhKhJKBaV9WYU0d4P06jr1Pt15wjTASa+/J1a7Xkw4cPTlwR3MfPpRNmWHEnS9IJN3y+aOTkipCbmbiMeBMOht8Voprcu3fPtHZx3MkhUapxYu1vBRDWNvyybylDl8DI1MIWghiAGTo5thGcqniTE8nQFZYuEEK9AKHvaKShoaGhYQS1i7Gt5EXqnoAIiiObrQqMT1K6i5rd973UrorqCZBaurTVqzaYHVjWT5WC3/W22oxdFwHJ2JWrmTaH3377zfxOuK5bw+eBZuu6Gux0Ix1aksxVYQ1phA/6XnoGxgqEt9IIW3VMBKUgeI2TkxM454oxL9rmFfy/s+eWzkggtqu+791ms4mFv0Q5AaUNlueguiYgYiKzfDLrx+97SCtEIzgNDQ3HiH3bOdW28aSRD6p2TCscCAgTlDNQGw3g3Dm3luxddD43DIOT2iclhO2OfVa71EAR7JJSWHB2duZOT0/N9w192WTb7du3J7/JnTt3qn6nBw8eTALed0VIJ9zqm3ymaMrJFWDuJl4Sb6ItXU+fPl10Lf/85z8PGgzPkm5Npq4l77c0jbCGqCBzjXlNXvpcvIqQlJCdK6atDIuONUlUE+kcJXUltimETdVEfNTNrtXQ0PA5Y9+2jeLydCygg6oajzHGJLF2ycQR2bukZlVM745g6dU1TwS6z6hRUkpxkTW1TkqqyZKMmFYKYQsSc5oLiheITdyCVQh6H7dHKXlQw/GikZPLx9HeKDoYPpeH/M2bN8XPkLNz1ZCRpd5coI6gaImcM6HobClLINcrs2HUSbnQcUkntqLUlExIJEPMym3z6vfOub7ruk5IjpxXvppjIhSN8NTjOnxXF31dx/zZLwOHnFA4hu/ymK4lB76e8Dyx3IYaUhJzkiQqAcUDhvY7TiBJ+y7WLukDdAbHucQrQlJq4yBra53M1TnR65ZaukoZu4C6TJ4lksLIJfB58uRJzeEN1xDN1nXJuKCsJHvjm2++wYsXLwBMg+ElCP7169culw5QMnW9e/du0fuKvStX40Rbu3JWrrk6J3OdZc0+GpKdi4otApQ+GFvlI8nQ5cb8+afyHJQ+GGTpQrBziU3sutU1OeZrOzYc63d1Gdd1rJ/9OuKYvstjuBbpb0PbOcnchbGd7RDUE2coJxjJyaTuiXNuI+fz3nNiFMsVFaGtXKLY61pcwLZ/unnzpufPtAvOz89jnZPSfvJl5bZzfZNDIIw5JuezMnZ99913+PXXX3d+rx9//NF9//33xzkQa4hoysnlothal4Lha+JNtKUrN6uQm4WYgxATDoYHRgnXgpaCa6RhwJ7ZmYMlcS8JKtSoTTUs9U7ciCRDV1BEVqACX7yEbTJzF4sugjJ0AdCzf0fR+Tc0NDQcK3RbSY+JeoIwKRQmk2LV+DBpFIPjQSr3MAyS5r0jG6/j+lfa3rWk9omudbJPgLxk8+J1tZYuTvNvqSWcwXNJpi6Nx48fR/fGrlZzwc8//9w6x2uOppxcHtyhVROJN6m5Eb/77jv89ttvs+dcGgz/9u3bSW0TbqBy0i+rJdruxTVOrAa0pJJwFfhd1JBacOczDIPMNEXVJNiyerEAgIgJQmfHqknYl+uadFwNHldU10SjEaKGhoZdccXOgaieyGuMdaiicoKx5klsn6UwY9d1Ys89996vuq5bgyaSEALjt06x5ZgLjM/VN2FwrZNapYTrnugK8ceGkLHraK+v4TBoyskl4artXLkUfDnk4k32gRCVpVXilwS9A1g8y7RLMUY5TiR8CYSXWBMpuIiQBcZRmkooBQWpahJz6JMSMyEFPCN4mUtDQ0PDrjiGdovWi12WVe5J4pIwkXSKMYPXyjm36reNvRTXjTVPQBNKueD4fZGrFC/uAZ1ef0kfasWe1PTZu5YOKI015mqdhIxdAMrphFtQ/PVDIyeXg9kb41D1TeQGffLkSXLjWqgpcrRrPnJuqGqsXDqNMEPqmfC6XGMrRan2Sa9YAQ6CB4L1ahiGSYYuUP5855LiXqcIRReRiTVBq2vS0NDQsDeo3dSqiWBSmJEmlCQoPgbHh23JhBLXPNETXrtOgM1BSIqQEXk+d1wtWWFLF2MuGL6hYV80W9cl4DJUk6UphJfi66+/xqtXr/DgwQO8fv06+kw5daAUXnz37t1sGmGNmkwh4pvNVYcXleEiITYuQSAlzrmtasLVh4OlSwdWJtlfaJZu5UgxCYGbDtj+f9zW0nWhn81CI0INDQ0Xictu16QtFbIibW1oe7tg7dqwehISmJwhTDJJcDxC3RNQYL33fpDMXV3XIdiwzM+52Wxc13XJhvV6vVPNE7Zz6fW1KFm6rPomFu7evZv0kW/fvnVfffXV5MCHDx8uspCvViu3Xq8v5M/yn//8x/3www9zSQKKCQ4aDoumnFxDLJUov/vuu/j822+/PfTl7ARLJmb1RMeacAMr1eGdc7PV4S8KwoQofaRDyJkvs2mS+cV7n1QcFotAICmTvPmSPhgqQ9cudoZ9l4aGhoaLxGW3aSrrYbR2cRvcdV2valBFxZva8lg13pF6wrNkwzA4rhJ/Udinr5sLjNd99dL6ZLvAqnVSA56kbUHx1xuNnFwwagKY2dJVW4DxWQiGPwR2bQhqUQqKv2gsrVtSQq6wVlBPOu991/d9DIR3wRbQdR2TksTOFfaJnZsjAC0zV0NDQ8MhodtU1eZmM3dBZe0CFc51Y1rhLkxUSTrhbOauy8DSeM1DQifKkfpoX3/99aLz/Pnnn5POjydcd6l18uOPP7YO9cjRbF3XADVphBmlm/X333/f66Z8/fr15HipcVLCx48f3e3bt3H79u1slq6bN28uqlp7FRiGwYW0wbG+idi5QjpJM6ASKhCe6pqsZLYOW+VFfMvxPa9LXZOGhoaGYwVbcqTuCb8O6ol3aeHclSIjyaPUPQn7rQF0FHs4BNvW4mudy9rFODk5WWSNy9m/zs7O3M2bNxdZl3L1Tt69e+fu3LnjgW3JgWEYcP/+fQzDgFevXmWzbT1+/DixhOWQy9gVYm6b9+ozQFNOjhxzDP+Ypcs7d+5c+HvUzAwdwt7FbEGydEmsCUL6YKfsXG70Jp8COOXCi5IrH0E1AQXBy2NYmnrS0NDQsCe0vUtWg9pc55yzMi1K2vdhGGJbThNNsR1frVYdgJi5S2y/CCmG+74/aHD8BSd+mUAnt2FXxNIaJ3PV4aXWyZKMXfvgUEmJGg6DppxcIJbWpKi1dC1BqG8yuY5//etf+OOPPw7+ftxALQ2KF4h6Ulsd/jIROhesViuEWBchJp33vu+6rsdWDdFeZX4ttU9ihq6gnMR6JoKrrmsyh0aYdschgyuv4nfY9/rbf+fzwjUMFnYAPBMVgdQ9QUhsIkV0QapJeC7bVt77aO3i2JOr+l5yCkktbt26JWTkQj9AICn+r7/+cg8fPvQvXrxwjx49Ovh7/vTTT+7Zs2fX7k/6paKRkyvGIdk65/m2ZhO+/fZb/P777wCAP/74Y9H7Bil2L3z48MHp+BN3xCOUvu+95KlnqXm1WsnslxM7Vtd13TAMSRC8ijM51Z0aKHUwgqVLQk2g0k8f8dfUsCOu+2963a+/4bC4Tv8HGbQ7lWyErV0Y4080MTnlxXt/1nXdahiGVZic6p1zG5lwEgXFew/vPVar1bUjcrdu3YrXfPv27SrrFZDP1KXx6NEjvHjxYvZ8f/zxh/vHP/5xvb68hp3QbF0NB4dVjIlJyaED4fe1di1I2xiLLoJqm5BHOdoA+r5fiWqifcpaOVGqCfO12Gk2NDQ0NBwGREZiG8sTQ6FNjsqJo1pVIEVcFHJJCx/Sx8c2XWqfiBVYW7p2SRksKCV7qQ2El/jOs7OzxZ1MTf2yQ+N///d/L/stG64IjZwcCS7C0qUxFwz/+PHjC7+GWuzSWF4GxDMcZsOco4KL7E8Wb7JaYgcWMsH0GBUTJ52ldJjHCO3bbktb2tIWa7kOkGvldtc5l1SND2mFNUGJmbtcIClu2/5z5sWonKCiEPOxo5RCmInK0tiTXZEbz+ySTljGXy3u5HjQyMk1w9IaJ3OQoLNjwVymrqtMjQiMqYMxzopFO1dQQ5JK8JJG2JFqItI/QqyJnC8gdpbynlc9yLhuA46Ghoarx1W3VbVtmVJPuC0Wu21MK8yxhCC7blgkEcqEoKxWKyxJK7yPonIVmEt+8/bt24N3HvvWbGvphI8bjZx85rCC4Q8F3eBYdi4t/c4VXzw2SHxJSB/sgpTupONZrVado8wuIRNXEm9CRRdXRGL6IP9zZq6WoauhoaHhEmC0sUk77NyYuUva7ZBlUexcp33fC0mJ9q5hGFYAkuD4zWbTOecOVpCxZFO+7Axe++Dhw4cHOc/p6Wn8Xjn2tuH6ogXEHzEuM43wixcvnGXrmkv3d5E4Oztzp6enScauHE5OTrBer4v7rFar7D6r1cprP/BmsxEyIooJoGJNQgeUFOvabDanzjldsEtUlehJdqEaPBEUAMeVoauRo4aGhkPgmIPAVTvnuO4JQmB8aOOTWlWSHh6jmiLW3lj3JNTBcjLJJc+RyYK1Wq0W1Rq5CoRJxuO+yAy+//57/Pjjj1d9GQ0zaOTkCHCIeJO5TF0XjXfv3jlRTnZNIbwvVquVl5mw9Xp9Edcgs2mu73u32Wz6ruv6kKVlNQwDe5BPAZwOw3CqCErfdR0XW4znBKkmDQ0NDZ8TjrVdC1m0XCAiDgC6ruM2mTN39U4lOZG23jl3MgzDSUgt3A/D0HddJ5NQiTIOxMky13XdpQ3yl6QXniMgt2/fLp4rxJ5cSwLTcPVotq6GBH/99ZcDlikmc9XhLxonJyf+5OQkaQRXq5VfrVYHaRjFysXpg51zXd/3nXOu7/u+FzsXtjNrSbAkgmIi9i+uCA9V2+RYO/CLQq0vvOG40X6z64P2W6XQ34cbY/4cxhpUVlHGJE38MAynXdfF4PjQL0SV3DnH2R5NXLdYEyC1bs9NTL558+ao/nTsTrmMpEQN9WjKyZHj+++/P/g5//zzTzdXdfVQ0HVNgHLWD405S1cgJS5XnPHk5MSLijJn+5K6JvSaA+Ahdi4u0AWya5FCcgKqCB/2Eak/1jbheBMJyhRLVxs4bNG+h+uH9ptdH3yuv9UutihRT6gNFvUkZu5CaPO5rRf1hCajhLycO+f6YRj6YRg2gaAMcu6StWsO5+fnxVTCu+DGjRuz39ucWlKLr7/+Gn///ffe59kVu1i7wn/h2pHH64qmnDRcOJaQEcbp6emhlI+9z8NEAiTzS4pJ5UGWAPg4i4Zth8Z1TTo6XzJr97kOGBoaGhouA3OKbEmppediuRX1pAvJTBL1xG3jC0+dc6ch3lDXstIqeTIBJjiU0n+VmMvaddU4dLbThotDU06uGEukxHZjpRDVpGZfafjnYlF0YHyoDj9JLxlmxISYxI6q7/tYmAuA+I9XbpvxJdY1wdjxRVvXMQXCHxqNcO2GfWYpa77zJed3W0/+3ljyP9/3f7PvLG/t+x86gPm63C/HHri9AybqCcYJqd45N4RJplVo26N113t/2nXdSYgzPHNpTaskbTyAWDX+slCKN9ETgTdv3sTHjx8BpNXh98X9+/erq8s3fNlo5ORI0XJw2zg7O9up4z4/P4dzzszKZSGkEI4Zu7z3LgRJxorwwVM86aBgFF2EUkyYlGhcl4FJw8Xjov8L+vw8CKkhI3ODlsz/OzlI1/Q5JC7rXvpS79nP6XOr/358ilHt4MD4mLlL1HI31j6ZKObS9kvmrkMM9tfrtWntOj8/v/J0wnfv3sWbN2+u9BoEz549w08//VS1b4s7OR40W9cXjF0LMNYUVNL1TUq4cePG4paaZ3rm4lJ0PEqtfC7ERIIYh2HoQgphqWkSLV1IY0xOQj78xM6FsXPruq7T2Vtcs3Q1XCWcc77rOu+c85pAhNeTJRwzWEvpGH1ufu/L+KwNDRps55JVUMRE6p4gxBG6NNYwxp30fb8KxCXGGkr/IeeVSbIlsSOS6EUvJycn/pBJYJbAiisVSLKce/fuXdblVGNpPG9rmy4XTTlpOCp8+vQJzjkhHxc2Upe0wzkVhYmJANuZryQYXlUMTmbOQIHwGLO9aCuXZIe5qI96JWgk6zgxp4yE/6O3XtP/VSsf5ntZCon8L8Q6w/8TqtR9acpKw2HxubRjqm1OSEqw5wpJiXVPQP2AEJTNZhMnp1arVVTNnXOu73ucn5+7uWrxgXD42uInkr1ST9qdnZ1duaLS0FCLRk6uCY413uTdu3dOZkdCXvNZ3Lx50+8aJA8sizXJZfES6AxdxnYMw+A2m42oHVJ4cQUgzpCRrUsXXlx1XSeKi9jCHDAOxlqGrobLwhwhkb+m3p8HRsYgyRw0GbEl0c4S+H5yH1tExbjmdpMcMT6HNozrnnD9k9B2DyBrl6jnCIRkGIZo6RVrV1BPeu4HEJQTrZpIRknvPfq+93MFGXNZuwIR8d77CUlpaLgOaLaua4pDVoe/LrAa2VLDO0dMBFoKp8beiXKyWq2cC7Embsy6FYmJPDqqEhw6rV46JqQZunjw9Vl06g3HCbFNGcTEA/Bd1w0YLVfyfPDeD/zonNsA2PBz59zaObfJLOuwzwbAwM/1udV7J9dU+VkaGg4Cbo/J5qXrnnTYFtRNKscjkJSwrFyod+JCQhTnXCQoopjoyTEhJUB9H1ZCbdbLXezV1wXPnj1bsnvrjI8ATTk5Qlx2MPyLFy+O6ma8aEuXhYKCIrNcE0uXG7N0RYJCZCVJHezTivDx5BeVueiy7RWNXF0t9O9tWa/CoD6uouPENhKf0zmS51pJqbCauPDeHFsl1kbOhoQQKCy7spqYtAeW/UvfR+3/eBy45jYvx/8x+t9K5i5OJb/CWOOK+4JVyOoYlZO+751kgERFP5cLfBfUBMBbNq853Lx503/48MHcdvv27c8i69ZF1JFrOAwaOWk4Wkj8CaPW0iXZufaA22w27uTkBN57F7KsJGmEYRAUNwbKR2ISZtp0yuALHUy1wdmXh4yaYNm1LIIhxCM+ql0mQe1CeDJxKPG/rv7zycIz0+LFl+dIiU2879V/W9ZliUrD1eE6t0NErPg/5gDEzI2gWlcY+wNR1FdCTrqu64dh6LG1BXcyS6XJW87GtUvRRR1jIgTlS4g7efr0KX7++eervoyGPdDIScNeuHPnThw03Llzx9fGnQiWxJ9oYpJLK1wrhQuBURJ+hATEd103UU4kjTB3ShhjTGRbL4QGaREu6fjcde68rwN2+X6vy2xvztokhIGf0zpLJUmWYLXSZGQAkRR6BD0mEJLAxITIR5JSOyyJ7REpaQGdQ2IBQJ+TY7dYIWpkBdP74Lr8x68S9J/z/P9DmnVRAuQjMXHOnXRdt9psNicAVqGviPZeUU5k8msYhhhroqGC4SUGxQPw3M/VkpfQh+6N9+/f4+bNm4c4VUODiUZOGi4Et27d2smata+lq0Yxye2zXq+tWSUHwK1WK7fZbHohKEJMKOjxpOs6mTVbBSvXXNHF4nU24nI1OLbvnf8nll2L1xPpEEKSqCOalCjSEWM/wuh/GIYhISwGSUnIEF0nB7VPSAm29wXXDkq25UgMqzCiqjD5kN+OiEpWVTm23/kycV0++64kat/Pp+45/j9JnZKYWhhhwkr6BFbVWUnv+77z3k/SCQeLV4K+7/l+jWASkiMqczg9PfWfPn1a9oUo3Lx5M17Y7du3/bt37/Y632VgSb2ThqtHIycNi/HVV18tIhChIdurtzg9PfVnZ2eLziHpgqWjWq/XUogxUUso37y+TlHfHXmF+34bydj7UP2XHzF6kXuMwZOToos0cGtoKMJSSIQUODu7ViQk9NpUSISEhHUDACEkEgQvQesSJO9p36xsIsqgXBYRj6iQBALf0bZEZSRSz6pjoqiQ8pLEr5AFp2X+usa4qjZSK2/0v+H/odh8O1FGPKnpwcolRRj7zWbTd10X+4TVagUhJqHQb9W1WTEmRFQSnJ2d4fT0dHKO0J8m6z5+/IgbN274jx8/4uPHjxNlhAlJDnfu3PFv376t+hwNDSU0ctKAR48e+csKii8RlRs3bvhPnz5NtoWZnmQwbwX3cRV4kuGTbRZ0MPx6vXYhbTD6vsd6ve62CVdc1/e9pBJOZsu8EWcSOrXopVczcDVf1xeHL+F7qRmEqNn+uE6eb90k4y4gVcSN2ayYiDChYFIyKJLCmblku8dIVPg8vCQWK/kYXtm2SCERdSQO7tyYBUnUFJmdjvuG80XPPp1bTwDEiwjfVbzv6PmiOJXP+b+5q0LxJUAmuIikRIJC/+UYJI/QL3iqbxX6jCT+EJl+cC59MJC3cQXbVlXwe20Wr+uKFndyvdHIScOV4RCKCoP8tMk590jHmMySDcPQhZkvTiccF5H4ZaDl0ixd8bqc8so3fFnQv7lX1ixe79L4Ca2UFAkJlNKhyAWn8dVkZEBIGcz70PkScuKc85y5x3uPruusIPhIMjAGBnPlbVZOdLwWExQmMKzEZGNVWEkxZsW/eOvXl/I5l8IgCYGT+OT/p9r+2D8gJSxi6YrWLuecW6KazEFUFa5xUgqC//Tpk6msCCRjVym+5FgsXU+ePMEvv/xy1ZfRcCA0ctJwEHBg/O3bt/379+/FUlHtX/r48WPsJJdUij85OfFBGZnsV5u1a7VamamEJeUjD4ycqnfCvmOowZQaoGkvfsMXDE1GCBIzEp8DiYUqrmNCIuRDVBBWPDAlI8MwDJGU8HMAG+99QlhkH2UDk7ebKCeBrCSEIQzOnCIhMTYLKUmReK1YI0jNUieqijzSbHZ8byIbss4kKrSOv/8WUP8Fg/8DTlm7oNQThAD5kJUrEhMm3vI/leK+ACTpyuS954Lca4LgT09PTbsXby+eYA+EMcFRYWG9k4YrRCMnDZcGK0j+w4cPcM6Zlq4cMZEsXdSwmoMHJiaiqshr5xzW6zXOz8+dc86cWXLOua7rsF6vpSPSWVri4IlUkkhKQkfUZiUL+BK+Gx4bWOqIrNfPhXgMwxCfG+pItGwNw+Cdc1EhCY9c8JDVEVFGkiKJirAkagqRkhgoL9fEnzFce6xbAkBskh0ApxSTLpD8Tjz5wzD0lAWpF8XSUxyXej5RVWAE1YuKEtbJgDAqLEyuwrV/sQH1h5rJ/1yg23EiLR0wphaW/kD6Aq3+gYhN3/fYbDaT91qv1/Dex0xdEk9iZfSy4k8spYSD4OfUEok7scA3+i6B8Pfu3fMvX740tz18+NADW5v5opM2fJZo5OQLxuPHj/3z58937mElMP7Nmze4e/fuomPnLF1MTLR/9uTkJIkpsVIKh0abCQnHlEDWi2IiwfKCvu/hvcdms5FKvglBCQHyUUlBqpbEwZAMznzqh4/v3/D5w1JIvJ8GtNNzH/47WUKCqcUqBq+7NJZkcM5FJUTIBykjm81mI9siYWHlRMjNZrOJGbyEqAzDgK7rmECBB/7yFYRZYrFGJjEl4sdHICJCVkBqpKdUrLI/Ky4gVZNeayuZnvFmVbQF1BNa25RCxuTep1m7iMh29P9JJqsw9g38v3SbzcbJBJgmgxx3IgrJrtm5BLksXSUyAtQFwt++fbsFwjccFI2cNBwUOXsX48OHD7h169ZO56/J2pWLPQFsm5cQlL7v/TAMMmMFYEtSkPrmZTCTzNLy7K0LsAgJ0Dr+LwFqtj2uk+c6oF22yeBDL44sWxitWkJSYtyIG7NrbTASlg2CKoKtZWsjBEWeM2mRYzebzUDvxTEnop6Ej5fauuQ5qSYAkrTAcZDGM81EUEQViZYYUlHiayExPs2MN3nN70n3ZiQrnqyXAYlCcqiA+obrC0s5YVVQiDAUSXbb2EM9QRWVE11lve97UyHRVeI1UdH2Lq2eiFpyiDTCgkPFmjx48KApJQ0TNHLScCm4deuW//Dhg9mBSyFGksrNoAwraxdDSMnZ2Zm5z1zGLmw7DK87jAAmKF2wqWhiMlloxpXtLuY1lNAIzfFB/45aIWF1RMbvSimZEBJRScI9IDVFEssWjPgRVjv40Y+2LSYekayE/RLFBER0QHYxuSYiSRwHY303DkjjtpigbN2Qo9LBCooPFhmkCkrMhoeRqDBZmcSswFBUpEI3yPoFUlYCaYpEJVx7ovRSW+VcwfrF+zZcTxj3OT/Gdl6Tj/Cfc/R/EyuX+YfY1mr00hdNkIsxyaURzkHHmegUwjdu3JgEwvPzW7duFe1cd+7c8W/evMGdO3fw5s0bfPXVV7WX1tAQ0chJw94QteTt27fZhujdu3eQoL8lWbrmAuNDHvdo88rJ3YbNK8adyHmtIoyhIxFrV9wXREB0ZiLVecVjpANrg5XPA0w0FCYB7TR45YFEJCRuDGBPgtlZKWHigDEOJCEdrI5gzLgVX4tKohUThIB3Of+wBacblviXSayJU9m6AMRsXTxokwG/vBaLF8egULxJ9O8LCZG4E07lDcqUpOxemqxMFBUiS9FqBlJG5Zox3r9yf1cF1PO6husLRUT9uFpz0AlBgfc+Br93XZclJrWwYkwEOo1wrsZJwKIZspy1S8edvH37Fnfu3Jnsd/fuXf/q1aslb9nwhaORky8Q33zzTTU52BW3b9+efY9g70r2WxIYX7Jv8T404xT347gTbvDX63UkUYK+78XeFbMQhWNjB4SpJYRJTKKcNFxfOMOuJeu9sm+RCgKo1Lv8momIU3EjvLAaAsqqBbJqCbHgdRjVkmEYhomFy6dB80nwuwsxJkJOgsUp+VzW/1q+C1IRnNueLFphnHNus9lEgoJAHHSKYQTSAmX1AqknACSrV0znyspLIB46E1gSmA9M7Zkw1FBZZEKESJh8UP7cnAq62b+uMXjSiZVBefRjrBVCVjpNxnmSaxIML4HwtI9n+5Z6nMBKI8xYGgifIySWajIXb2IRk2bnaiihkZNrgJ9++uladWhaQcnFnljgdMJASkxERZH12r7FgfFCXM7Pzyfvq+1dq9XKr9drd3Jy4nWH0fe9Z5ldghflUQ9MGHrApgcwDccLTTysbayGqH2TgPbMEi1b8uimlq1Jal8hFEw6hIyAFBOv4ky0SkIkZCMV4b33w1aoGESt8eF4IVQg5SQGwme+Ixf2iSlTPVml/GidigHCQkwosxdbvRJlRdK1iprinEuIiuyHYAUTNSWcJ7GPscLiKJBZrg/K9iWLniWngegkoD6s+yIzf30O0O22IpwAKehOxacExWQy6WVBAuGFgIgTQNu5vPdeJt4YHGtyenrqT05OsgUZOf5E7Fzy3LJzidUrh1YdvuGQaOSk4WDgYPgcvM/7mrRqkts3VzHebVMCRzXFijHJxZ2EIHgXqsuLfQXAOMMlAYzOufjIgw0+b26w0QYh1wN6sA3YGbZkk+yfIySOYjbYLqUJCRGGmE2L1REYVi29MCGR81FGrsn7Ycz2FcmIXGtYB++9qCaRlIR9ct9f/M5kRjnMJoOzFAFJoDynZE3SA7OiIimH/TaDV5LJC0REiJAkaot+zamL3Wj50rVYOMvYooB6TVRogNvsX9cEpXZbTTp5tS1mtBOCwhNgIcbR930f7y8Ylisr3iSsS6xcGmJ7toLgP336NFFLSuoJExOxc80FxYeMnhG5NMINDRqNnFwDPHv2zF839QTYyr8lwiKxJ1LrpARpfEsWL5nAlP31OcNsE4BJ3Emyo1i7JEAR2M4SI9haHNl2ZLBGg1JzYNtw/HCGZcuRXUsGD/r39wFQZAQ0yA9KRYwfgVIvQDVHvLJqaXLiKX6EFRKnLFwYrVwDP7JCwqQJYxxJYiMRMibEzIeg3UziiAnEcy+D9kDqncw4gwb2MtBnEsBxKZqoiLIi6gcTFU/2LiYsoq44ik/xaUA9V6dPFBU/xqUkiTCYYHk/tXmG79W1zF/XH0RGuL3X9X7ihIU8ch8i2+UeWq/XbOcCkGbk8t57K96ErVwIJCWTqct/+vRp1tp1Gbh///6V9Y8//fQTnj17dlVv37AAjZw0JHj48KH/66+/3IMHD/zLly/j4/379/2rV6/26jQ5Y5dOJ6yD5L2fqiZCTNjeRdJ23Jel7qCEwKogT3EnHkCsdSK7hQ7De+/9MAzSeSSDT2Cs9SCveeCKNDi62bqOADSA2DXDViQlNDCJ/weklq2okLhQlR1jHIkuhLjxY8ashIjkFm+kA+bAdrkGpdYkColcv0oN7Ll+CX1eDMMgNpXZQcYwDE5mitniJQNzWheXYI+Jdq9hrCrvMGbbEjLQO+c6qiKfBNEzAdGLnyosprICin2R9wHSTGChbWE1RTI1xfgzIV9CVOg/KP89IW5ZotLajauDr4gZZKIi9w5o0iIoKH6z2cSEGdJRhEkxDyBJZy+QWBJt1WIywvEmmoRYCsrSTF0CVkysGidz1eH//vtvPHjwoLRLwxeORk6OEN9//73/8ccfL7UXClVZZ9/z3r17/vXr18X9tFry7t27SaNuZeySeBNt7xL5We9fijthJcXK4KXtXd573/e9d87FDkSISYg5iZW3jUFpHJjKNtnuR2Vl4kVvuHxoMkJgEqkVsPi7CmHpui5msJLnYYAf/yvh/zJwrIdT2bUwxpRMlBEotYQITLY+CRMiISAAEqUESiFhwiX/XbZt0SOIiFelxOZ7bLPZJAHDHLdFti+pzJ4oKqABP1u/MCUsSQrisN4MovekolgEZlCV6onoJDEqoIB6VWBS1BO5dmAMoJfPFtsD1UZOFBUhdLNfesOFgGsTMXGntt5MBQ5M6hT5vu/9ZrORc2C1WvmQeAKr1cqfn59zUonE0hXIiPfex5gTraroeBOuc2IRl1IhRrZ21aQRzm0rVYdvaNBo5OSa4unTp/7nn3++so7q7t27/s2bN4ven9MJC6yMXRpWUHytvWtJ3IkgpBSOXmCEzmYYBhmIxoFn13XRphMGfzxTZnmQd6pzUoIiWQc5D+PQ17v0/TWWXk+OkBDZqM6wRYP6mM3Kp+pEUlUdW/tVYtnSJMSldiyTmPBxGAnN0HXdRoolyvsKSdLWLZAqws9Z+fOkFtF3EBEGUYu+f/7K6buPgcTyXGYZvPdOyAtUEDooxsOT5UuC6Im0dH3fx7gUtw2YT6rOa4ICIiWOAut5u3PlApCUVcy5Mbheri2SEr1Im+ULmb/o/wn5nnb9Icwf5zO9//e9htz7yW/BbYXf/in1xES8DwMBie2JxJys12uIOk9B8FlLl8SgMEnRdi6JN/HeJ4qJrnNioSZTl04jvAv++uuvrILy+PHjvX7on3/+eZ/DG64YjZxcE3DcySE9k6EB2LmTE5Ly5s0b3L17N8nUxemEazN2hRkc6ayr7V0yI8T76uxd0ujruBPKPR87DJLY4yCu67oBYRYalOJVBqKOVBQaxPKAd2LlODQu4rwXda27omYQpQkJD+xkDKz2lYFGYsOgJQkc92lAeWLV8mNmrfgcBYuWN1QTg8gk50ZQRoQg03X4sA/XJIn/SbZuyewvx4/oDFyaiIT7cfY3siCqCINqBMXdhKjI7UPEZbKQ2hLjVEApieV5IC0Tq5Yj65dFVPTijSB7p5QZ58z0xEnWL7rWhHBBWcDkdwC10b5g//qS7//Lej8X1BIi8hy3ZbUJcem6bthsNn69XvNEFrz3nDY4Zu0SWJYuJixs5ypVhhfFhE8udi5RT3bN1JXbdlE1Tr799lv/66+/AgC+++67WSLz008/HfwaGi4OjZw0RDx//hyPHz9edMzr16/hnJtYuUoFGZlwlILitb1LZoJgxJ2cnZ0lBxMR8eG12aOFuBN/cnIyISkyUO37fvDeD8HqlVThxrQWRUJQQP2A2LuOrbP/XMC2C4JFSOJjmJmekBFWGzCS0Pgcad0RM7OWJhy5xac2LjOGhP9r8p7yehhTASd2M/r/RVIi5INtKRw/4rc2q/haK53WF1yDMHiOx/J5mZxwXIoQF1knj7JOExa3nZpOsmm5MXA9iRUZxlTD3TAMSbYvGCSk67q5eBVdV0UH6sf3FlUlvHZ8vcA0RTEiVzHbjsT+xUpLw+EhbYwnlTU8msTEkZ2Tt/d9P2w2m9jeMBkRW1d4nry/tnRpMiKB8da1a8XEsnKxYjKXqUsghRd1Aca7d+/6169f21+kwosXL/Dw4cOqfefw5MmTy5H6Gi4UjZx85liv1361Wjn9fF+8evXKzNtuxZvkMnbNBcWXap7Ia+ccrLgTaoiLKYVlvVi5wowWJLVjkNx93/dD13UbH6R6AJvwOha/Q7Dc8ExaeJQOIw4k/CWoKJ8j9NhYzR7Hdfo5PwKcYCubXSshIiDiyZmxhIyAsmcxQXHOrYFppi1+5PPpGBLOsOVJoQvXP/C1uzF2JA56hIjI9xQ+X6KABBLASpKpmuwD/p34twpEJBKh8BslSoDEqvhRUXFAEsMyiU8B0oxf8shEheNUXLB9OcrkFR4j8fBpjMrKGSqLJjhCUoj8TBZ9nXLtRFKAkcQkREW+r/CdTuJUSkSltTt1oHYDQKKEx0c3Fk/NqaHx/hX1BDQJJkq9PGdLFxTZsCxdOouXkBQjQ5dWTJJgeCBVTKxgeMG7d+/MYPiB0vA3NOyKRk4+Q3z33Xf+119/vZCe5+XLl1XFpHJB8Zyxy0IuKJ6nDXMB8rJfaKgdUG/tctuMXtLhx4GeqCY04yUD0bU80nOOCeDsTWzvujD7xZcAPcglsN2IM2wlz3ngTqRx4Ec9+ymDCyENXddtgqVqErA+DIP8ByIp0YSEiQgCyRVS4iijl1yHH61bnrZ7PUhSnzF+D5GFhUe2bgn0Og5819CFSneBpBe23kPW+5Fg6rohE+uXbIIiKjLAz2X8ErIij26MKUnqp1hB9LIMw7ASZUWOkW1yDNdR8WOciigt0QIm1xfaOrOWinw2IS2w2xSTqLR2Zzky3xkrrJa1c+OcWw/DsOm6br3Z3jRJwopuLHjqOW29tnQBsV8rWrp4fwl6l5gT3qazdpVqm1jB8LVxJrWqCeP58+d49OhRdvu//vUv/9tvv5nbfvnll8Xv13C8mB9lNlwJvv/++0mn/ezZMw/MeydrbtIwc1ONv//+e8nuWXDDJg1fmJ2J1xOIB6zXShWBNLKWnB0acH9ycuJZKteQlMIyW8X55dfrdRysilLSdd06DDrXzrm1pxlyhMGnDDTVrHZpcN2QgQseb/3dyeDcuTSNrxutdTJwsKxV67Cch+UMwJlz7pNz7pP3/hOAj977j865j977j977jwA+eO8/AHgP4L1z7r08H4bhvXPunXPunff+/TAM74dheO+9530+DMMg5/gA4MMwDB8BfNxsNp82m80nAHEZhuHMOXc2DMMZgDPv/bn3fq0XIclCkvjRGxbErutirIofrWnJ4r33m83G8z5ClPZZAJjnVe+dvB9fu6N4HP1Z6XuwlnPv/bl8p/w9d133EcDHYRjiIr+1/FbDMMTfHUD8XZ1z7wDE39z6b9A5kv9U+I99kv+d/A/pfyn/UzONNH0nEzspPZ/cR60dWg5qb2K7I9+7TDjoSSvuH5xzm67rNhjjFiMxkefST63Xa+j+Sixdq9XKrPzuvfdW3yjbeL30qUJKNEGx4kt0MLzenos7uYh4k6Vo8SbXD005+Uzw5MkT/8svv1zItJiudSLphCUYPszoupAhyO0bFA+kCgoHyOvMXTdu3EiycwnCTFNcn8nQ5X1I0yiqiXMOod5JJCh93w/r9TrOovMgCMDaOXfuvdeDiIl6opQT7/3FBbFeR/AEnx48CbFjdYT3Y/InvxvID+5SlYTT6iaB7PJc1AxkYkb8VA2ZKCW8rwymw3vH/4cbg9s9rRs2m43vum6QlKPARBmRitLehxokHEvCMSSiQrjR/hO/W0MFTb73GpV0iZLS931WkZFYk/DZxgsK6YbleuSzcGwKgv2JLGByP3OtkSQAve97UVW6sF/ntjVTRLWI6YihrF/eKPToxgxfK71OXsOIWeF0xRgzfyWqirom+RyJsuJcEkS/U0B92L/69/yc4UflzvNzpIp4TH4BIBJhjKRSXkcLZzhmWK/XsSDjer3GjRs3PFd9l/ucJ9a4Urw1IScEBjtYunKKCbcXVoauuZomguueRtiruLmGi0UjJw1ZPHjwwP/1118uF6g2F3eyS1A8pxXW1i0+Rlu7xL5VytrFBRkBJPvItvV6HTuEYZtKWDoRUU2iYuKcOwdwHl7HWU5HKkrYXwYYPnwG/fYNyFq2hHzE5/woAwfpyMP3Wx0/4lTAOakNSQV2fi4DERABETuX2j8JbgeREVnC/81K/+sD4ZiQEfmeZNAgg335LlT2reR7FMgxOWKhCUQp/qSGwMSLsOPpLQvSuHHLGPT1JNavbqyTAgAxFsVTimKMQfMOgAsJMFxIRyzbYjYtbNMRR1IQrF1iAZsQlUGlHfber4Sg8DaXpia2qtfHGBU/ZgGbLIGAcDxNQlT4cyONeSt+9wBaw4T0e3KkmvDEhqfMfDJZhaB6CVEJSvta+g8Am/Pzc9/3/SD3d9/3kZjoeyTUPPFiS9YxJrJNlJR9LF28/+RCCEJQdDD8mzdvJkHxr169SmqcLHVh/OMf//C///77omNq8eOPP+L777+/kHM37IdGThrw559/4ptvvomvHz58mJACjdq4E4EOiue4E4ukhHSG8blTMSictQsYa59YWbuAbSYuGbSUCjKenJwISYmKSeg9oq2r67rYAXnvzwGcd113Jq+FpLitnL9COhgO44hxRtMXAlavEtwxF/qoQ7zPZECqZyp9JqCdH52z40cC8eBg8lgnBGM8SU7tSF4z6RQy4lSNEhmsiDrix4D5GEwv1xb29YHEmAHt/Nn8mLqU40MiQZHvTJQTJh48uB9ChXdrG+/DyKkd+4CVEnqfyXYeJMn2cCMB2KoxAZMij3IOaWP8VjGJVelJYZi8dtt0xPKo1YskJXEgB0nWLyEeRDoSwoKUkEwKQno/qVyf1FWhgH5HpClJCCAfXdZ7I6A+fD+LA+ovG3oy5yLbJXrPpC1CaueK7YIf1ZJz59z5MAzn8tyT9XIYBql7NKxWq2ifRLjXpX/yoRgjX4uhqkRwTZOzszPk0gbLpB4rJjqFsAUr3sQKhhfkiM39+/e9kJO//vor+377Yp8aJ//5z3/www8/HPBqGnZBIyfXGLWFGL/99lv/22+/ze7HVeJfvHhRDEyrQU2leIHO3MWotXZx1i6ZZZIVop4Y27FaraRzxmazcSSXy6yW+N83m80mEpSu686HYWBSchYIS7R4hc6rx3ag2rnU750MFI4Vh7g2n86EZy1bMgCn/bIB7bQwIUkCVN1o3dJkJGbZQiGAnQmJJiwYSUpSIFGC5aEIiQxE3FhJfvKZ+DnZsdi+wQP1qH6E8wLbN4T33quBfjzGmlgQskIqjPn7HTKDl0V4KJ03sJ0gSLZb1i/v/URJ8WQDE0VFCIu2fiEEzPtMkcSAzo+1VKSgYgxkF1VlGIswJkRFkxSQuqLXhWVF5IQJSnzuVD0Vlyoszo0JAMyAeiC1f4XX8ftzR279ushroPsusXLR/SmqqBAT6QPOAZx1XXcWYpuEpKyHYdiEPmQgRZ4nJCbkw/utKuK9t1STiWJycnKSFF5kSxerJqUgeCYWUt+ktviitnjl4k2CKyPz7Tc0NHLy2SKXsctKJ1xbiPHvv/+OM5e5uBOrGKOGVIq/efOm//jxY6Ka8HNWUORYHsmztYvVE01UdM2T9Xo9ST8sCP5eJ+cSYqKC4ddd1wkpkUDlGMTqnJOO6sRv1ZMNtoOHgdiIfJ6jJiaHgCYjhIllS5G3CRlxyrKFUN9DERImDAOCwiExJMjEitCjSUgUaTHrkIjS1lFhREfqiPdbqxYFhstnj/5zUT7kf6JiSOSRbV3JPnKPcv0S+r8l373AIiwSvzK334EgZGJCXIFRCVGD5e2BbmL70tm+xN4l20yi0lHtFCYrYv/iGJW+72NleiYFYsXyU+tXUpHeK/UEiqjQthUUcXFjli8mQFFVARGV8NmT2i9eKUUB8hvMWr+47Vr6I18XyGd0o2rJ9Uzi5ISQEzdOTp2JagJS17GNPYm2rmEYBrF1yXtKbIkPcZACIR1CXLi2CceYnJ2dRUsXYFeCF1LCiomkELZISam+CWMu7iQXb/LgwQP/4sWL0qEmvv3224uXzRquFI2cHDFCxq4L6wD++9//4p///GeyLleIUQfFy3odd5IpxhjXcVC8FF5kksLkQ4jHnLVLiIm85iwmYeZJXk5qnqxWK79er7m+AlarVQxCDrNbg3NukI7Fh8w/GImIZNj5BOBGeH4Stq/86B+XGVc9W+mXdvRXTWi8rdpHWIRE1smsJA+U6TVXNk8ICUghcSqFpxttFjHOA6miwXEjE/KRISmT9L9IFZgk3S9fCwW4C8Ea6PPEwoc0KxvjZkgRiIRNk4qu6xLrlvx3mVDwfWkRDYYVg6LjUZbEodAx2W2kggCKLIliQkHvE2uXtn2RjcvLOfg127xkGxMWhBgVjC4wGbUn6oPb/sBCXLqu65wPQevOiA8ZQsHHYSz8mCgp3rB2SVA9lJqiCY0bY1ZYTUmC6YmoTKrUy2fypBq50eIl3wM3y7OqioWraK/m2qgS5J4jghsnQMKEhLQZ5977867rzrz3Z865s77vPw0hux6As2EYdGA8E5NEleFMkaHv8t77SFpOTk4mgfBCSDgQni1dod+Uybwk+6XOjClgUiKWLgHXN7lz547PxZtYyMWbBCt5xJ9//hnHIRJvotMIc3X4UoZSztQlGU+BbbxJw/GikZNrhmfPnvmffvrJbOlzGbt+/fXXSaVZAPjmm29myU8uKH4u7iRn6bLqnVjV4bUHtmTtkmKMCMREiEpNYLyoJApeZqlAsSfDMAyr1Spm6eJOCYGYuG060FNsycmJc05mPqMdBGOnL1+gY4Jy1cSjBnyN3IEbu5rqCD1GUgJM0gIzERErRRwgCEFxblr80CAXCfmACmiXOgRua7+IqUHpfIlVS5MSJiR+O1JlhSd+njCgT8gY6EvAOJCOq5iEyCCd40Z4Hdu35AfYbDaTfQWyf00Myi6WrpljTIvZMAyOrmeyj1i/QgrW5Dj1uR0fL6+ZtDBhYUXFZyrTM1mBilGhyYc4+HfKerXZbGKguxAVbMlI33Vdt9lsVgikw6ngeoxkZKKm0LZYS8VRcD0MRQVIs3+FzxKr1oevUbbF9la1T9k4latux5a+v27H6L5NJkAwpgqO6rn3nvuBs9APnA3DcN513flms5GUwlw3ywusQHigrJoIeRHFRNbrQPhAVnwutTCI6Ihiop8DIymZq3Py5s0bfPXVV3j9+nXWPWFZukKNkytVREK8SVNljgCNnDQAWB4UXwsmKayaWNYunp6rtXbxc87fXgqM14REqyfn5+cx7iR4gztnKCd9359578+6rhNCIo+RnPhg1fBjkTce3CRWFB4AXBdYhIQG3pOAdmBaPNCl6X8TdQSKCDhSRBQxSRQSmdmU7ZvNZhI/gmC1UMcNoFgSN2bdEmtfJCGOYkgk9a+QEZ79JMtVHPTIOrJwmTEkQkKYgOi4EVJh4jq/jcMwY0zm4k/knLJPuOa5v8JO4DHSMAwul2pYSAJfEx0bB8jhc0/Ow8TFh9TEgYToWf84sBbLF1u/mLRYZAWjCsEEJSEqFMiexKgIQQlkImb46rouEpJhGHrv/arrusT61YUikFBB9kJWhLh4nxadhFEAUn8uee7HiZXY7NJ9Pgmo53XXATyBgnSCRNolnuhgW6+uTRTr1fhQW6cLcYqbbYGfAeOk10QtAU2Oee99KX2wDoSnGJNsZi6xcTH5kG1Sc2wXUiLWruCUiI9iXeNg+DkEq/lO4GD4p0+f+lbj5HqikZMvBIcKiue4kxx03Mnbt2+TYw5l7QLG9Jgcf2JVhZfz1agnlCVFOoikxomnmBMfpPwwU/bRe3/a9/3JMAyimsiMp65RIO855nqlTDr6O73KWUg9o6dmSZN1ntQAmnkEiIQQEYlkxJE6IrOLHMsBVXsEKclIrFkDVWmX5yFWaJL2N5xfSAfbwWI8CTCxaiV2LSYk9Nkg+4RBWqIa0aDf+9FSKNsmxIIJCP0ecX9BydbFFjD9u3LMij6WsdlsJopFDQyCNPlDs1okx8h+THi15QvKtqXOUyQumrSEG1DePyoqIKsX7RfXabIiz8M5IklBIAOyIKgZgTD0m82mc1vVRGqsRAsXEZCVHzOD9QBWgdhkVRVvBNeHaxDykqQohiIrUESFvtdsQL33XrcVqeRyRG0akE6kgNonP06KyIRGDHz322KtXLRViml+2mw2Z13XnW02G1HaN33fR/UESAr+JmAblxAVDn73fqqaWIpJydIlREQyd2lIan9NSqQAo5CR2jonQkw4GH4u3uS///1vnDS1LF0aT5488TWZusTSZRW7bjgOtArxV4z//Oc/ex3/9OlT8+b65Zdf8N1335nb/vWvf+11Q96/f98D26B4YJvLHBilYqux4pkXeQw1TQDYFWmlwbSq2OpKuPKaK8aLtYvgpWK8ZD4R6MJXklueBpwxY1cY6K6DZH82DMMn733soDabzSfn3Ec3Vn3+hDFYfs0DYqhYBCAd/DvKMHZVkNgIWYCRhHBHHgbiOktWYrVyVLgS43cSK3bz9+jGyuwfEKp1u7Tq9nsA7wBIVfZ33vt3blux+633/p1s32w272UBVfnebDZS+TtW7x5CxfZhGKRa/NkwDGLbOHPBzuGn1do3esE44xqVF15AtpHwHcZq6eGvx1XSxS6W/G86qvYeKq/HdKcyEOJCjt1YqT0uHVWs1ufkRdShpdhsNsmiz9mpCvJAjD2K19dRdfnNZqM/Yzyv+izJ55PP5Ej1UsfE/fVnp/s1Jlmg/7WuCr4ehmG92WzWm81mPYSsfvJfonYhVqYH8EGWYRg+bDabpCK9/H/5f83/efX/f+e9j1XsESrWh/vng/f+gw+V6hEG1eG++0T3Y4yrw5genVVKXTMoSYvrXGLbjMkuuB25Kuh2VbW9CTEBZfTzgZj47aSUtO+xrcL4e34KfcN513XnXdet5f4HMIREKxFQqgn3UwIJfpfELqKa6Grx3o+V4rlv5O3WdyIZu4S06O3ch0sKYXl88+ZN8liCEJMHDx6Y1/Hnn3/G58F63vAFoiknF4jcLPhF4Oeff8bTp093Pp4zdllB8X/99RcePnzoX758Ofk8c8UYeV2ttcsqyCgxJ6KeSOdSij8B9ldPVqvVEPzqg/d+s16vhaCch8DHE+/9p67rOM5k5YOly4UUo45Se4qlhGYa+Qt0bkyteyXMxGXUET/OKnuv0m3S9tjRhsGjl4Eg1CAcNHgHkmrLSRA7r/MhsDRsk+dRGfEqwD0MHGNMClu2oFL9DsMwdF0XbVo0CPbqc8VBjLZoyaOoHaJk8KAgF0dSep2LHSnFk1gWsFKge20MyiGh0gcXUwxn4kz095HEmlAMS4w3kdgfUqZm41OA7aCW41DCuhif4fMB9aLaOMn0Jdu89x2tm6QGZusXKOjdj/at1UBFHgcKpnchIYdX1i+oYpBAUpdlkv0LlJ7YUz0Vn8aocIpmJ+1XaCuiXc7746mnolQ2JlZMQmO6YBAxwZbUCbmLRC9MVkkcyjmCncuRRZTfCwDY2lVSTSSVMGfomlNNgLyliyvF83qGkJLbt29Xf6+leBONhw8f+ufPn1ef+9tvv/WsnJSC4Zdg34nihsOikZPPDLmgeMZvv/0WPaxWxi4NydSl19cWY5wjKZa1KxdzogPjQdYuITbAOKvkVFphZGJPuO6JkAYZaANpQUaJZwgzYlJYbRUGACtss+qsQFl5uu0XFQct4VpiitPwfp16f2cRXCZR+4In0fRsppAP/u7cGOoTZxn1wJ3WTeJHeHFk2fJj9quEgIDIBj+CCAmTET7Gk42LLWJMjOTRUYV2ydCmZzTlOceQaCIi3wsPeELcQowjATCJIwGmGbNyrwW5mBJ5c/oPZ/fl8wPTwb+1D2MJcaGBftU5NpuNEwsXW6/6vo9khb9rubnYsqXPH+JHvH6P3DEWaaHvqKroI9nNOAtW8rher5P0xD7YvsL2pFK8BNU7VXmeFyEojgLorXUYiUmsqxLeN0lZDCIpLm8Bi6SLyZnVjsl9IE12jqgcsq0L547PHU2s0H3LKcqjYuLG4PdPzrmorjrnPgzD8ME5x+rrp7DfGYDzYRjWwzBsRK20VBNRSFarFSRDFzciOmWw9z7J0EWfL6lnIs916mBt6RJSwkloxNLFpCRn6dol3kRbukrB8DpTl6CUqUu7SiRTV8vSdT3QyMmR48cff8T3339/YefnjF1WUPyLFy9cKe4kV+8kDPQcx5189dVX/t27d87NZO2yCjJKzIk8AikZ0c9DYGBRPRG5u1T3BNuOwzvnxFKzkUFE3/cyq3nWdZ0EvgtJiRl3XAiE95S6UwgJxoG+vHah8+fXMjDLXePO0IREPjO9v+d1mFo2EhuE8ZioI578254ybEGRkAwhiYXMXChqhtFuIXVoOLPWht7PsubEWJewnx+GYRLQju3gNGbaCoPMZGDDA14mB24Mfk++W3nNhCUcpglEFfno+97nFBH1/gBScsTbNJmhc2FfUE0Xvsb4XBMXntVmYiPnYWIQrt3LvtuJ6tGCmIk10TPnyTHOpfVTdDxLuKcR9o/xKYMq+hj+H5GsyHqk8WcxPXHYJ5KVsD0JpAfGwo+eUhJ7SjHM5MWPiTmSrF+FdVGlcSq4HgZhCZ+DyVT8XGEdP8Y+R7VnE0VF1h0Kqk0DQltGxMQDY4FFhKrvPmTi8sFy2nXdBx/spkRQPoblU7CBSrV4tnwO5+fn3vtthi5tJwbSjFwIqon328B4SzUBplYtUU1OT08ntU1kHyvOBBjVk1u3bkUyIo+7woo3sRBSCHsgH29yKFjxJi1T1/GgkZMjQEhft+iYn376Cc+ePaveP5dO2AIHxTP++uuvOJiYq3ci2MXaJUqJWLu0nQtIyQh2VE+Ase6JFG+01BOpexIGts5vPerrQDZEPZFlJa8ROndP1gc5L4M6TNkf/J05UlFoILtTp63JCA20vH5OBCTxYgscWbZgqCOsVmCMsSkWPKTXCSFBmlkrEhOfWrk26/VasqpFu5Y8ht8tWra2QlhCrpLXMhD13ns1sJZBfWLNsmxZPMiXfWXmXZEJ/bskr+fIR8nupfcNryfn4v2Z+OjrmKzcAaJ8WN8BV4VnQqIVFsvqxRYuVjKIVCSKi1JzoiICJL9BcoxqdwCUiz6Gc/F5YlC9kBgQUem6DnPWrxA4zxYwtn7FYHoiLTqjV0JMMAbZJ/VVvFJYiKDENMVBFY4LXVNi/QqKEBMyVpKKmb/iH+QA7Z60Z96woEobFdotsXKduW3sWSQlgZi8l+eBoHwM+31yzkkxxnXXdWsXkmt474fVahWVE8kSKdcl5MN7H2NOhITIel3XhD6XZ6VEqya8nzy3snTdvHkziQcV9UQe+YsDRnVEXt+9e9fnKsNzvIkoJzlLVy7epBQMb25ouJZo5OQzwNOnT/3PP//s5uJOOGPXv/71L//7778nDf1c3AkwtXgd2trF5CJn58qRFP1cqydxdOKcC7NQsUDj+fm5A5CoKTTA8H3fD85t04uGAbHz26xdnd8WYBMVRTzbcWYx7MMDEEEySx+e96EjTTJ7hes2bRBLQWQjmUmkc05UEiEgtC5RH4CkInvMruVJxZDFkerhKWYEREpkHz9VSSaEJKwfNpvN0I0Zvdg+5n1QRtiyxYSLVJFIRMI+MvPtN8qK5bc/fDUJmbNtWaSlZO2y1nmfTyGs34fXl2JMhNDoa1sKvp6SHYxIh0lILKuXqBHyH7biTMIpolqk96HYF68ygiXHSDtCx8TX1v76uewXiG8coMt6SV3shL2MlqmY9ctRQUVHRRZZTZE2yblJJfq+67po8wqTKUJKxI4qaooUkY3rvFJnuL0zyIpcK7eBkbgQ0dPPk/7ikO2etHl8/4NU3dC+iJVLUgJLbElMzDEMwwcfEg4IQcHW6vVpGIazrusmqolYuuR95blSUADEjF1+Lr6ESQmQV034mPD+iaULQBIIL2RkqXoixOTevXv+5cuXRUvXvvEmDZ8vGjm5YORmIC8L3333nf/111/3ksZDSuGElFgphcXaJY8la9edO3eixYutXQIhGqXAeCYjmFFPgqc3bhflRILjRTkRhWU8bWK9icHxq9VqMwxD571fh0FBh226z24Yhm61WrFaEscZPOkkg343KhSRoGDbeSYF0jDO0PJ3Vfvbxj8hExJ+dFOlJHakTqX6BakjSLMXJdm5QMRDYnU8KSRutHHJ7OLGOSf1AJIYEznvsDXmx0dPVi1WSbAlG0mmKiaDAHSl9kg4/BZxoC/3MA/8Ja0uxSMkpEB+a75PdCpeJjw1BKREPuS3zNnA1HXtHYeyL3jArtbHzxrgeJusZ9JB3+HEvqVVF1knn8vaR6sym82meIw+J53DkxIUVRQXFBP93IcYFSEoSCcoYnviR8UhFn703kfrl0yaDMPQi/2067rEooUQh8JkhVRfk6zIer+1r06C6zVZYaLiSVHxpCYzAQPA6kps07k91v+JGcTfg/472rqZJONwYx0TqfIu2biElEj2s3cA3g8h258P2c6GYZAsXTF98Pn5eVRMwnv6XBC8rMsFwVufjQst7quaaEuXBakM/9VXX/nXr1/j7t27/vXr18k+L1++TF6XLF2PHj3ynKWLLV2leBO9LpdG+BlVhrfQguGPDy2V8BVDPI6lm2PXAK7aLBZh8AYgTeMHxGKMEdy46JTCAt1IlfKgc3pCaTh59kae66wieuYo95zTCesZJ2CaWlhecycij957f35+7vu+H87Pz4cwUF77kFbWhQwufd9/8N5/oJk1SfMpqTxjSs/Q6UUrAELqTjem3GU1IqY/BaJXWmd+SRY3plvVr2MguAvZrJBaqyR9qGSoOUcoLIYx5W8MCnXORasDxo47SXeKkN53GIa3Yd3bsC6uB/B2GAY+9v0wDO/pMXq8kab/le+Q/d5nwzDI92mm/Q3kJio8XsWldJRyt1PpdUWBKaWwldf6mIAkPa6jtLi8XZ+XX3dpylvvvZ+kAeb/g/48ehtfJ53nQqBTCmc+r9ffv6zn750/O39mOiaSVFmn0y57Srms9+HXervYBOW99TGyTl8L/xagmfvNZpMUF/Xp/3Yt/+ewnPmQNXC9XscUxX5MiR0Dtv22TeJ7KabiDvfc29K9Ket9uJflWFC643DvRxXBb1OBS9rkWJgQlKLYb9Mu82SGLNxGSZsV273Kts+cXJHvOrRxsZ0L36e0JZze+b0PqZkdpWqWz+tHZeXMb62+UTUJfUWMNQnX4c/Pz7Feryf9DqcKlvU6VTA/51TBVoYufQz3qVZfy5YuOU4/Sgph6evlUcoK8JhAqyacQlirJlbxxVK8SW0wvEaLNzl+NOXk4hFnfw6FZ8+e+Z9++snl4k5KGbvE2sUZuyw8evTIP3/+3NVYuwS5uBOBWLvCjExyvBUYHwYOi2NPhJA455xVNV4Hx4cOAUCdvcuHGU4/2rti4GoXfNU0IxgtCV7N2snAJXSymzDQ2iCkIcZoERPrhlNLjEXJfunj98KKibyOgz/pMLkTl8Up25ZXNi0aVEyC1BE6f4kbCfvzusTCxeeT93JUDNGrLFsyQJRB63q9joMTHgiISjAMQ4zfkNdAGjMir7XVibfzOv7P8yCg5rxymLpvJufQx+QsY7zOWp9TROZSDO9j5+IYkhw4tkRfW1jvrG2WggGMvwPbtWTmXO5LOaariE3hYzzZyFjl0ecN0OcFVIxK2M7qUDyOrwXbtiaqKwBcCPyPqopzzgVF10mb4akavAsKS1B4E6XDkfrRdV2/2WxESYmPbhtkH1+DlBSorF+80DqOi9EZwHRq4mj/ks9Pbb28zrZ93idFIE0bFyhdMLaxbGu3nSQ6E4ISYkk+OOciofNk50KYZBqGYaKa+NTOxZMV0colr+W6hax471lRmagmQlrmVBNt68qlD2bVRLdjtdCxJmzp0qpJydK1tL5Jizf5/NDIySWABqZF7BIYvw/m4k4YlrVLwHEnldYuvHv3DmLtksdOBcYLcrEnTEzkOddACbNKQLBvib1LrFvhmGT7arWCU/auEBDvaH+/Wq0GAGLHcN22YryT4FYhKd3WOw5gLCzX9320IIVBdYyf8N6fYrRIJdXlPaUWZcuH9Nd+mnKYB07SCUbbAIiMOLJqualtK85mApOYj0g4xJIlj0xKaN81gE3I+59UdHdh1rjruviIcUY5qgOOZk2FjMhsNbYD/aTDl98tEMLESiX3pewjRELHlwwq2J0H87yfgPcD8mSiRFxqCIgaCJsV3HP7eu+zZICP2xcGsZrso69tvV473ldbrvT6JcHx3vtotSLSM4lNsY7ZqBTGfIz8v5RVTcevAEjtdxzHIuv5HMq+Fi1gQ8hAhhCPAsCt1+tIVrz3ru/7GOfhKV4lkICY9UusX33fJ8H0QlCGbaX6SEq8sn75MeCenycB9i4NtE9iY6DIilyrkBWM5Avy2cLvkG335Ln8ViDl2Sn1xJMi5dMCix+wLaz4Xi9+q0AlxMQH1aTruvVms9lIWwZFSqStKtm5AEyC4EOfFivDixuA65qUMnTJf6+UPhgK3I7y4xAC4cXSxYHwJUuXlUJYOzYscLxJrsC0xk8//VSzWxXof9RwCWjk5DODFRRfE3ey2Wx86MjMlMJ//fXX5Pi///4bX3/9tX/16pWTlMKy7fXr14lPWFQTKzBeIOoJEw95rFFPwozRRFERkiKEg5WV8NZJ9i4JlJfc82GgFIOj1+u1Pzk5GcLrTRgwSOpRCEmR9WEQwikrpXMUa1EMBnfbGItTAKuu66KCAlVfwFOAvafMPxqqQxFCEmcPwyLXFMkAxuB1rWYkqgg9RpIi6/k5rUsUF5+qJVJvZBMeh2Gb2pctUolvm2dD5X8jn5lVC+5V/EjQeICYrRnC36unmA/ez4olkWvIHTd3TI6UcJyL/p3D/y/ZZKmZ+vPzMbn3OBQyHXzy59Xkkf/cWoXQ+8u+TFyseBBWPnTMSC7GBJgWd9THQBES63fk9by/bAMRGD8GzUcVVwiafA4/ToQ4Im8xPTHGtkLaDlFQnBvTFPdBAe5cyPLlVC0VISW0jWs6rZDGqMTnTtVWcWmMCteC4uKPjto8HY/i5Lsq/b+53YOaeAkTLtJ2rRFsZ865MxcqvotqglElEXtXtMsNw/DJORcrwnvv1+fn57FNC7Emsd2SfiWQEmmydHYuD9hB8LydyYhWUHLB8BnVxGvVpHYkrm3cEggP2JYuTU4EVgrhXLyJhV3jTRqOEy3m5HJQvDlKXkfxRs7Fncx5LIF8Cr4cgrVrsv6vv/5KfKOMXApBjVIGEPbBWussLy17bRG+b27QpeG2ZqXiQX70+5biTyTjSvAQS+yJqAfnYQbtU+i0uEOTuIu3njzd4vd2znFcSsyj77d+5ujZRuhAETzSCDEhPni59WvZh56fAZCZwU8IcSN+6w//4Jx774KFQRaMsSNv1Wd4E/zob733bwC8kfWy7zAMb4dheDcMwzu/9a+Lz/29G7PeiD9eZiE/+bG2gPjqrdgRtk9EG4XMWPppbZMYt+Ap1sFRrIfY7fy0kvMkVkP264xYkq7Lx4rMHaNiFMxjOopp4Ovk66fzZz9X3/eDqHkA5LnPLRJnMbeUzmEs8b2t9898z/E7sfYtfU/dTBwKv+bt1jp9TOk4a71cm46BcRQHQ/+FSYyKH1XXONnhM7EqYfDMdTvO5H4L954Myjn4O8aOhft40gbIozwP+7zxqq1zzr2l80kMx/uu6yQtr5CBj6qNOjPaMWkPJotq986Qtp0xnsSPtiyOJ3kb2qpJG+1D7CBCrElopz6t12v5btfDMGz6vo/xa/I/5D5ktVp5JiZA2udokoIRSR+WKbgY+0d+LufRGboElmqSK7ooRRYlxsRKHywxqcDulq4aYqItXaWxUKgbN9ne4k2OD42cXBKsWW0LtVkjZDYgJ1uWPJjffvutB7Y3/r/+9a/JflZQGrCVY3Ok5OXLlzEIjhssYJoHXYLpJBA+pCz07969E/UEvL88clVbXk8zRJ7XSaPt/Rg0KA0+B8pLh8HPV6tV0kHoYlmefMR+JCgyCDgjgvLRj4HiMTB8GIa3zrk3CB060s6bO8FYfTg8/xg61k9hdi92uDA6YWy902e0v3TMMWCWzs3Bsu8AvHPOxcGFcy4ONuTaN5tNJCWBhMRFPkc4z7thGGKmGxkUrNfrWG3Zj4TuE32H5z4Qk2Cdk+947Smg3Y22s5jBixc9EPTGgB5h0McDa3VMhEUKaICfJQm5QbI+RpMQfUwXKtmv1+u4jx4YyzXJdVmfS59Hn0t/Z/q7LC21x/D3Ktei95HrDgpvQmI4MN4ifPwb1Xy3+/6GfJwQDv5erf+f/g8WrmHouo5tjgn59kRU6N6IBKXbBmrHQfwwDKIUfKJB+0c3VkH/4L3/sF6vP2Cbmep9uJeTtkweN5vNWwBvQlvxhp4nExaeiIrfkp5IVLhNGsZK7Nx2ycRFbOPCZ5i0e6G9/ETtJtcp+eBp0ojbOrlW59wb3ZZJ+xXa9k/yHfotMRFiyP8ZmQyJfQu9FujsXAkJkWOBMQOlTh0sz3VMCdu65LnK0BX7XJ2cRl5Ln60D4TVYNRHwmGFJVXiGjFmA0dJVm/Cn4Xqi2bouEe6K0wrP4b///S/++c9/AtjN2qW3aWuXQAfGc4C8FGX03rZ1yX5i65IYFIlVccG2VbJ3gWJMxN4ls1UY7SVJ/InEowDbIHk5pQTIB4tFtHE5F6uDewCxwnywFWywjbVYu5C2UlSBMAg/dc6dAjgBcOK9P3HOJZWbgaQyc/Rky3cs14d0YOZBti2+Fk9B7X6cdZUg9mjbkufymgY+Sd0SP1q2YiA9xiD3OKAatjFJgwxInar7gu3gE33f+/V6HS09YbCH9Xqd2HVkG5Cm1J0L9i4Fiuv1VrzJZrPBer2e7Ge9lz5u7pjceWtiS3whrqQUi2J9/n0gn0HANib9/mx5smJOOB6lm9qystYsWcf/mVxMCTCJQQFQjkNBGDxaKY7VfpDj+TPq7Xw+47tJ/uPqOhHuDdf3fbSFhf9CtIOJ9csHq5Q8OkpPDAqoF8vXsK3n1Llt4HysUO8oxbA878Z6KtHmFR4nFjCnrF8Y7V/R6jVQYUpUtHvS5iFNdy5JOSRjGNcziQQN4wSOTOLEzIBd10l2xTNRc4WYiGrS9/2wWq2SivByXWLX0qQDRFLmapqECTcPIGfnirYu2S9X10RUE8vJIGmDS+mDS4HwgpylK1cVXlu6ljo/Dhlv0nD5aMrJ5aHISlhWPGTObZldkNmG0g1uZcjY1dql1RORgfUMjFZPAFtelkaU1ZPcLJHVcOdmqbTVCzSjxUWwZEYLYeZrtVrJTLmXwXbolKKCEmYoY3XhYAN4v9ls3sssXVjeBCXiddd1r733b8KSqCnDMLxzzuklpif2wW6gnn+Q7SB7Rnguikhiz3DOyfW8GYYhzoDyc59auuK5kKb/jV5tsW75oI74dMZRHqMyQjOQ0abCKokfZ5ETlUTNlE/SAGuLjagJ1mw822lktl0rFbIvUpVlYssK+2StW3LuklJgHUMw0/B6W1HI7i/fBX+fF7HI+S37l96PVR3+7r2hJnnDzmUpSfr3tb5/S5GxflfrN9PfefgMWTVI/h/6f8jb9f+R/8fqOuO9IdZGraZ0lE1K2isflBVRIYZt5qkzt03PnaTXDWru+81mI4/vxfqE0cqZKMTSdsjzYRiisqLVFWnzqE2JCiwoFXuu3XNjyvZ3bmuXFfU2UUnCItf2GsBrH9pjT+1v+HwxbfAwDJ/W63WMMdHERP6bBWLivU8Ve51CWPblPgtIa5rIsQBMtcSyQGu1JOdUkMc51YTTB9fUNrnILF019naNVuPkONGUk0vGLurJ999/73/88UcX/JLZ/aRS/JJz51IKL83adf/+ff/y5Uv34MGDJDBe8Pr1a3RdNwmMZ/VEijLOqScfPnxwoqKERjjJ5HXz5s2YsYuzd6lAeH9ychLTC0smL1ZRJEg+dBxwzuH8/NyFjgXOOYSBThc6I62geFFPvPd+2EanDuGpZLPiugUxHgTAKYBT51xUTzDOPIqCwqk4JYUxAOgMXclAPSxR3XDbzFqJWhI63Bikv9nE7FrrMKCZZO7qVJYtBJUkqEecopg75vi8G1PzJil/w/eaqAYMmj2fbNOYUwtyweAbo8DiYATRW8eHgfJcoHoSFN2NFen5uOQYUZM0+HvT63P78/Vb+1wUOpVSF0abw/vwLDlgqhdAUD03KoWwTisMjJm/WG1hRQZAVCD0MfwamHyPk7TCWhHS/0FRdXLb+byyj5VlLbyvBIt7vV5dcwyqH4bBDSGxx4ZSFEsGMOecW6/XXd/3brPZdCGBSiz8OFB1eh8C3L33/WazWfXbP3esSo+Q1Svsu3LbFMRJOuKwnrN86YKOUfGRv0Vo8zCERBqhXebK74lq4ql+k9/Gtn3iJZAxsY7FVMF0fEyDrokJTV55bIlKLKbIf3ohJnoy7PT0NIk5YTuXzs4l+1hB8LqWSU41YYjNukY10ahVTeYsXaKasKUrh1wwPGPXenENV4NGTi4XHqF/tQjKDz/84P/zn/9Uk4u5eie14JTCS61dDx488H///bf7+uuvzXNb1q5MWmEA20bx/fv3TkgIpxaWlMKUWtgDcCJVl+xd8txRJjBp7B1Zt0IxRraEAYGgAEDI4uVcSDFM54MmKDLIBrYphJmcOOc2XdcJMZCCgeKdPsWWnJw458TWdQJgJZ27T7PbiA0jVpwO1x1rqkgnjbGjFruVtmRl0/96n2bbomUYhphyeAjw4XmsQSIkDRjT/cpgXqwqPtiQ9KBVXtDgKm7LDcSt7Zp0WOfn95VrM44zM2bx8ZokWARLSEhpH00qZB/DKjVZz99Dbr1+P762ycrC/hpMtjS0DYng+VjLCqW3rddrhJnpuJ6tW7wfMsQFqh7JMKbp5e8qe4y8j7ahWevC55hkmrK26+9R76Pfg76D+F3yOei/HbN/daEivewjZIytXzT5ER+Dzcu5bUV6qa/S9X3fee/7QFoiseC2iwhKJCputHXxJExMp+5pQsY5F+1d0u4RYlZE0GQMqJ6J3xZpjcHzPijcSOP3PnnvzzabTaLuuq2V9dwHBYra0zliIm2xXGx8bhAT7/00hXDJziXnsuxcsi1XDV62y2Mu1kTDCoQX5FQTfs2WLsZclq65eBOxdLVMXdcXjZwcKfapeSLphKUY4y+//IInT57E7b/++mu2AGOQVZMBgVWQMTQ87uHDh5Nz3Lt3z7969crdv3/frHliqSdc74TrnuiCjPqRqtxGFeXGjRveOQeJSeHnopyExh4IxINTDXP8CRMUnWZ4vV67YPEa1ut1xwTFh9iHMBOZdJYuVGXHWPRrzbN4zrmTYRhO+74XxeRkGIYTF3zbfvR0c22AOIsofZ90jC6tjrwZtiwhIRihw00eEQiJVkmcslVtNptolYFK+etU3M2giiDKdXZG/AgAGThN0lrmSIZgbva/pMRYsSXhPU3iMLeOPmc2xkSTCItUzK2zzi/g71v25W25GXh9jiVQ30myzVIN+LX1+WSwrmNLwv4TEhDuz2LMCceLzKktwLQWSngsKjTyXcfpfeM7sGJS+H+T20e/h+ynoW6fpOhjeA25dmlDwjrZL6bv9WNsikOo6bRer6UNirVUMKocfSAucVJFTbIk6Yadij3xY0xLJChMjpD2V3FCxoW0wWFSiNOZx/aW293NZiMV4uMSJos4A2JiOT0EMQHZjJmYAHbGyRIZ4XX022cJyq1bt3ywVMftc6qJBcvSJdD27+fPn5uqyT/+8Q//+++/m+dYWt+k4fqjkZPLR1E9mcOctasWUikeWGbtevjwoX/x4oV79OjRZH+ydiXra9QTC0JmNCGx1JQSaSEJXL73SVV56RQAJCoKgGjzWq1W0dZlERRsKzZ3oaMC9UUeQTlYrVaxs3RjGlBWT6KVaxiGE+/9Sdd1MaDUj0GmEjCqi5Xx9wcEP76j7D5QNgdQIcTN1sA+ISPhcWDblnMuBrLLo44hYPUIGAdS8v3IfSADZOuemCMigjkFpbSvHrgvJSB8Dv48+j1zJIQ+d2LvsvbJkQlF+HhTrmZJolLkID9K7e+QOQeA6QBdYHxXkYjINVpWK4H8r/j89H9KaqTI8UxcSmqLqDIbFWCfIy2iWmgy4b1PflveJqoOb9fqEp/XOofaL35vFswbDfH/lpxXlAlWU8QKhtFWFQPUxfo1DEO0foX2KVq/EAo9gqrHC1EZqK4KqCaKnCOQFAnQT9SnYawlxJmyNmFSJhaH9WMNpiQFO0KA+2azOe9CZrOu6843m826C4UVfbCwrtdrqVUl75MQk/V6De99NTHxfiywGCzFYwdCBKXWziXbgGk9EyAfBD+nmnDRRf3/sSxdwNYOrlUTIM0MmiMmtdgl3qTheNHIydVgMugX5KxdEndyURc0Z+0KMx3m+1vWriXqydu3b91XX301UU8se1doXDXJSAgKExMA/vT0NConnz59gnPbgo1W/EkIkE8IiigqCLOr8l6aoLgQgxJ33lZoBsJsHgeuBhtULATGsSdhVlGUkhO/9WYnxMSTrWuz2XSBxCWziDKDKNYqmUncbCsWc6cdY1BAVi2ZFVyv10kcCRORLgT9ynuRTcl3XedlwMcz+pZNKjeIWmItsgbPegyWUxbmtteoIPy2+vOE7yaxfPE+mXgQc59a65kVe5KzhOnt/JkPCR4U55QAwK4YzxMocp05AlCKQZHjmbiU1BYdc2IRG00YNdkBpjEnev/wOPmMep+5uBSG/v/r/yUTIBVD42l9PJcnVYUIYlL4MZAZ59wYoyKTJ24s+NghTK5gjCeJxMRTzEogL12/rV4fs4bxe8m1slIrbV5AzJAIyjoYlBOpAbPutunKz6VN3nKM9boLCQSGYZDEJ5xK3odCix4pMZnUMgGSOiU5YiKTO/K9R4JiFVuU7VYleNlmpQ6+desWtGoij6VYE/7/vHr1KpYQYFiWLoGoJsHSNdnO5Q2seBNt6dLxJlaWLok3sWqcNBwnGjm5QsypJzXWLok7kdcSFK8rxQdrV6wUr61drJ5Y1i5gK8fOWbt2UU8svHv3Do6C48XepW1eooiwmiL2LtmHlRNgjD9hmxcwVokHkZWRZ8RZ2fg8R1CC4jJg24HGrDt93/thGLoQjyHF1qRGx9pt0wWfI8SWBJISKzD3fc8BpbGTDjOJkZgMlMbUjel4o82BSUrXdUJOhKBIdqvNJmT62b7tEGcHEVIAuzGeZRI7Il+a9z6Z/V8abH2IAbIiR9n36VTAO2+bU0HCMZObWRME/T1Y30vNPry+hoCw+lIaAAtqfqcaK1i4PpOAcAzI3L5CJjTx0MpGeDQVEEPxiO8v63JqC93/s8SGvxs6bzYdMp9DoIkMn1N/V3PKlzpGr7LIaKKo8d/asn8JMWGyIt+X27IDsYHFFMWhvRKSIhXpu77vOVVxt+UCKSnxobI9glIzqLTNQlCoXYv1X5xzm812NkcC2dfheUxQ4sfCrol9a9gWV4z2rVpiIqo7MsREVYOPxEQIy6dPnxLlRBdbZILCbZBstwgK2bmirYtRijWxSMrLly+ToouCjKVrck5t6dql+KJGize53mjk5OqwWD05NNjalUOttSsXGP/q1Svsop68f//e5YLjc48AJrEpoqJY8Sfa5sVqiti8dAavEkEJ74/VaoXQQQ3Y2sIkC4/M6HkXLFKr1Uo6zV5sBwiBoH3f92G91APopfMOvu1occDUex1tXbIExPoifptJK2bV4kfZRyxbPaWyRSBaHAvCdi1r0Ez78fUd9D9uzSJvCtmnmDgssT15b2ff0ucGpgSDycHcPpaKoQeoS2NPrLowjDllaRdkLGja0mQqAVYsSib4PZn5D/tZ6kYtcZmoLd5P65pYxIb3YaVNyI3+Tkh1iCgRGb2P/IYlS1gN9HdfmjiT71yC+v1WTeHA9EhQ5PsIzazrus5tNptoRxULGMj+5ZzrQhwLkxEhM5HwgNo8ZR/lCZU44cJEwwW7qsSQANh0XSfKSrSy+qCYeO9j3RIhJJIqGGVi4rEHMaG0wd4gJlk7F9c0sSrCi51LHjXB2UU1+fvvvyeE5FCWrhZv8mWhkZPPHBIUX7PvLtauXGD8y5cvodMKs3ry1Vdf+bdv30YSMRccf+fOnZhCWD9Kdi4U7F2iprCKwspJ6CwiwZEAec7gVUFQYprhsA3ee1ZSIhlCICmhMx7W6/WwWq025Ldec7YbmUE8Pz/v2RoRZiY7AK6f2lnkO5FHD0rp68YgfSFL0a4lxCQMxKNVQsiHdML6fXjQLgP+jQos52OWzPouwVz8Se6arKB3Pt5SKeYUCmURmsSQ1KgyVixJLvYkE8sCFL5vtowZxx0cFgmR79Gyb8k+wDgw5vNYqkUpSJ73yxGXnNoyt4+l5gDJrPYk8F02MYGxvgPrePp+ZP9Zu9chwCopg9uh0BbGoPpuTHGcxKhg234lcSogGxhGC5eeiHHqvX2YdYlt2GZM1CHKMD9K1sTNer0eAGzW63W0bqlJGx/WJaQEY2yI9xRjwsQEMIssxm2amABTlYSrwOvHyuxckyB4bevSdi6NWtUkVwdtztJloVSbrSaFcMP1RCMnV4usemJh37iTXa1drJ6ItSvMhEyuxaoYb6knUveEITYvXTleHqW2iZFSGEvtXfzoVCphOWYfgiLqiRCU0PmIVUM83UIWukAEujCrJ5lputVq1W02m4SQgGYQqe6AG0L6U7Y5KKvGpDPlIHY3ZrmJ+/BsnAyGhXzVWrVygdSWdWUfMHGwBmdMGAQWMchtn0vnO0dCYJMDPVtdTEec24/31e+hCZSAFYgldrtdVZWcZUuf0ytblUCrCZrE6OOWBsnzOiYcTFpqsoLl1Bz6KNHKpr8TubjMREPczbpfVEC+fI7MKcrIKXQ10CST7Wfy/cmjWL9AgfWiipCiIlkIWS2J5+T2Tgrl0hIVYFE/EFQUBGvrMAxDICix8Cgpyl7UEmBbVBHUfq5Wq/ics3JpYiL7WMSESE6iXmhiYsWZyCPHmwhZETLCxRbZzgVMg+G1nWuXWBO9TlQTtnSxasKWrrkUwjnUBMO3eJPrhUZOjhSHsHbpuBMLNdYuBqsnoSAjgO1MycOHD5PijDn15N69e/7NmzfOUk+CvSvWPtGPEsinHhfbu+QRpKYciqAIhKCEDssFsjJg7Fw9tjOEfr1e+9VqNQQSMqxWK+ec687Pz6N1S3m14+ziMAzOuVg4DQBiQTVNUGRmMRAMVkQiCUGqtiSWLPUcwDgAovep+j/VWFcqEa+phDnLUs4ilTvWsmPJYXMkJKe46HgQK86kNshdyEcuVkWuN3dcCbWD1ZwKEs5R+p9kB/ByLj9aKLMxJIBpx6reL/xHLTtWsm6JShO2mevpu0m+A72PReoLhHz23tK/jUXkS/tbkP9XKaBeEoyE7UJKMAyDC7+rKCasDCdkRz77ENK2j2+/bd9cqLcEYOj7fliv116ISh9iSM7Pz32v4kmwvY+FoEQS4v1o37KICQCTmABp9XfZJnbiSmJSijPxgG3nsmxd+nh5zKUOLmXoAqKlC8BIUoKlC0C+6GLO0lUqvtjiTT5/NHJyDXHISvFaPQmDZJmB80FinxRkZDx48CAhJVo90Zm7ZD8hKjl7lzweyt7F1eOpsnySzWsfgiKQdfI6kJfked/33jknhMWFwZbDdlavC2SmW61WbrPZxEcoe0M4R5yFPD8/T/zrocOOFqDz83P028D8ONCVjp2vmZ/nZt4FOStZTaAzv4exrvSepdOlF0OEKrw2d8u9n/d+Eiifs1TBICFAkchk95lTanLKB79Hbn99nEXILCxNaCCxWFaqcsuypd/LypzF+/g0xmliq5L9LatVrSWrhtzkSIvPqDTq/bLfhWVhU9+RA+zvl6/DWGfum7uvatUy6//EkEkNynoomybqiijBol5J2yavQ5sFYPs/o/eMg/9OFYB1zg1BURucc15IiawjIiFEYxA1RhGUSEA0MWEyop9z9XfZfwdiko0zkdesltQGwQvmUgezahIsXQBGQhIsXea5gdTSVaptAkwtXXPFFxs+HzRy8gWA4060tasWOWuXFRgvRMXK3BUaOifqiWXvElIhj4eyd+lHOT8MgqJJTomgnJ6egskMAJyfn7vT09M48ykdMg2IHMeiIE2L6bH1Zw9BAelC1XreJz4PVggp1cwe7wgZFIQlWoJktrELxQ4FPLigbDMApgNJwxqVjQ2wjs9h6UBYX8scgZmzpeUsVRYxyakcvhB7wvtY1y/rLVLBx5GNRisTyTk16dDB5XPQwfRLEL4HlxtEW+ddr9dO//f0IF4G97xtvV7HQa+lTIjSYb2/tmSVSIt8H3OKDDCteWK9n0DfK/wZc99bIGnxGHNnwtJsbCXCyqpfrTrjg3oi4BgVUVWAbbvFr2W7vh5WdXnALqQEgXAIGQm7Sdxfsg8REO/9VjUJbX4kKJJ9C1urFrzPW7nkua7+Lteo0wlXEpNsnIl+FGICLA+Ct8B2Lks1YcxZujRylq7aYHgrjXDD9cTuVbUaLhw//PDD5IbM+Sb3uSnX6/WiAYclz3Jec8t3GtST+JpnYr766ivdqURIQSj9yDND8hgISWy4+ZxWx6Vfc3YUaz/OQy+dUc5DTDNp8Tze+6RjDJ0c58tPAjDPz8+HdSj01XXdmhc/ViqWQmLrYRjOh2GQx/OwLVkkX//5+fnm/Px8473f0HvERV2PX6/XcZH1YnnQ6LpukGD68N9Klr7vB1n0tqULn4vPF67TvK7S9fG5NqqgpPxOciyf1zoPXwcfsw7Zz/T1Wq/5O5aBlf7e9H6C0ndc+v34WDr33r8Xnyf3vrlrKP321nHW7yFBzHxuaz/v/eQ9+J7V/x99jXqf3H7q/HOfcfY7k/tT/3a1v9vSY3g/635T1z5wG8LtiN/eU9LucHHD2EZxu6cXae+k7QvrpYhibPfoHBte+r7f9BQA78N/VGJNvN+200JMxHLH7f2+xEQKAC8kJrP9XJi4A5DvSxk1qomAPkfS57OlS1Bj6eL6Jkuwb7zJXLmGhqtBU04+c1hxJ7/88otUlzVRY+2qDIxP1JMl9i55PKS9Sz/q7blMXryfVlAEvE5SC9N78VeTrPNk+aIZXYetwhM91t57RzPPUT0J/YNTs7VxlhHIZgDK/v7hPzAbwJvLZkTv4eVcuffbN6uQV3w2p/5YKMWgzFmqeFvOUpU7f8Zmw329GZCs9wkwz5WbGV+tVkWLnqWy7KJglUADuYjSbL9l01KYLbIo66xA+p5iF/hYHUgfnibrQopcAPlYE60ksiIz9zn0dn0f5exwer+a+8z4b01QsgYKrHuA1+eOk3Pra7euS//H+X8d3idaWDdjynMhGpFg9MHqam0LryHnEvJBqklkrHodP68hJkJGACwiJhRTkhCSGTuXB/LqSU41ydm5WDUJsT0AYKYPPqSlK5epq8WbfB5oyslnCj2boAPItExaCj4T5ORYmSGxZk8AmMWZ9IwMN4Yh7mTSaOpGVaRqK+iPOwHrXNZ2PWNVo6DoXPUyiybKCXuRkc5cy3rvvU9mzWW2UWZBfVBTbty4EWf3uq7j2b5E/fA0I+i3tUw2smhVhJfz8/OYIlPPoMoMs56p5vX8+Xg5lEoytwQiPTvzywqIVkHkM1nnEbD6wjPvOeVD/e7J+9HvW9ynRi2pURlYPag9trR/zWIdL1mP9PWVjqn5jNb+c98bW31Kv0PA5Hw59UVgKXW5z7Fer71W9xglpY/PudlsvFb+dl3mfpfcfc5qiv6slsKjv2e9dNuCsZthGDbn5+eicIjCMnDbd35+PvR9v0HIzCVtIbZp2304Nnlutc3ymlURfU/IOtnAz3PEBNjGmmhiAmAXYhL7vRIxAaaEJJcuGJj20Qzu0y2nBIMJS6m2CVu69gmGb/g80MjJNcWPP/641/F6FkLPUsxJrCzT8gwJN0TUGOPly5cA6uxdVoM5Z+9iyPtmOo6DERRgmhqSLV8AEhuY7uA4wBJGpyiDybBtoEFU7FSlY5XnCJYwfi0Ld8a0JAMIa8BkDYL1PrJfbgCTG/Dvu/BntwZz+rNZg0l9rjnCIvvnBl9EKifXUPpec/toQqEJoz6XZV/S/zG9Pfe9+VB4Ti9LfqPccSXoQWuOzOjPbP1GOTKyK+HzdfeNeR/RPei9n9q/vPeT37X0v7OgyM1O91rtvZoj4aXvNEcG+V7m71bWkfWRK7+bbZ9uE6nd856KKZZIyfn5OZON5H+L8ARbTGy83peJifdpkUVeD2AxMRH7lrY7Myw7l54IlD4YSCcMtWoioM+V7ftrsKuli9HiTT4vNHLyGUBkzKU3Z6168o9//COu//PPP+P658+fx+fsL5XYE2Ar+QIxOB7ASFD0jMzr169j46gbTZ75YYk62LkmjbQ8Wp2C9cjbawmKvGaColUTIFVUpAPTZEbOJYSFO0Xp3FerVRzYSKcq63hmnAdBPDjIDCRmB1/yfjWDYb42veQGXfssOaKh36N0raVzyWDImvnl9yh9fv5t9D76PNY++lzWb6N+v+ygUPaZIxmyXb/XvlC/SdXAuXQt/DlL39Mc8c597znF0Po/LHnPnALC59PIKXZzi6cBe+1Se94SsS0RFmtf6zvR9we3f54Ii7ym90yKJnJ7Ke/J9wu/pqB3WQd5DPtF8iHHS4FF3rYrMZHXRpHFCTEBpn2dPNbauRismvAjw3JC1IDJS1D1InQg/K6WrobPB42cfMYQa5fcyLvKoSy/siybU0/2sXcJWD3Rja4mKhZB4cabClSZjbjVeeQIilXJFxhJBhMUS1GRR+kM2e9sdZBWJyqDSu54ZeApZAVIZ92twTCf3xpQ82t9DXxOa7EGx4cEW9D0NeUGWHqgw9eXI065Werce3hjVt36bmr3yQ2a+XfV15YjHXzdue+Vt2u14iIWPSjOXVdAllBx8DJ/Fv05ct9rjlDmficrYYG1T+lcud9d9p0j3l4RjpnvLnvPLEENgZm7ntx/U5+D7z39febaNd0uWv8Noz3NtrlWuyfbabIJQNrG1xITqfpu7ceP0ofNERJ5XGLnknUyMSh9smAf1YTX10JPkpYyddUEw8/hP//5z76naLgANHLyhaN04y+VWmsaq5y9CxgbxVL2Lt0Ic/xJjqDIrJOcwjqP1TlYBCVT3Tc5jgmJVlT4tXSKmsBw52jM4pkdvZ5ZlvWgjtvqYHkpbQNswiLrctCDmSUzvrml5LvPXcec/YSvNfc+8l4+oyxZA1zZblmJauxfvE7/PtZAvaQw1Cgluf9D7jetWbIn8tP/2Zyiw+9f+t70+azrN869SDHU71siI9b15QiO/o7n7oVdjllyH1q/ZSl2ae5cc21I6T7ibfI/oQKK3vv0PyWw2k9rHR0LeQzrq9v6JcTkxo0b5n5z72s9CmHRxKTGzgWkNi5g2x9zHx2C4D0wOiIOAZ0tVKsm+2JfC3zD1aCRk2sM66abs3axemIVNJJZCy2zsrWLiUdpZqTG3gVMZ2pKwfEM3ejmAuQvkqDUWL50J8YdIT8XFUXOQa/NDpVn+tT6ZLBDM4PFmIfSoCC3j+yHTCpUvZ+e8dXnn4FpT5l7Xxi2LF78jD1FPvfcTHfJklXzXepBlvc2CbH2k/PJMbyQ0pb9bMVvPWCXeBN5f15q3iv3/7A+V81vae27634W0S78HkVFRisAetGxWtZ3NZeuu0AakxiN3KKvp/R+ud+Kz2V9l+o3zP7m1j7c9ult1voMKUFYh7nrEORUcisrl/f7ERNJGWyl0BfIcyYhtXYu6cd1XwykdU0E7IioUU1Klq451Fi6ZNzTMnV9Pmjk5BrCytk9d1Pu69EspfzLNU419i6ZmdH2Lis4XjfYOv4EmAYCHoqgAGkdFGuWTDowiTERH7LI//w6p6LwQgHzcj2zHe9cZ62P00vNvjlUEoU4yJFj5haMAbBV50Y6WCrGKiwdFM7FhMh7q7dL9svN5u8zgOZ1+rzZHyxzLuvch4w/WUJy9HufnZ3Nfj79fch3sg/x8wbJ0DtolWVuX/6vqf9sFrn/7L6KpKo/MsEcKSm1EzMTA9nvpfS/Lp2nZgKHzoPcufTEEsJGPsa4psnklM7KtQsxsSbc2Los+0pfrONM9Dn5uRUEL6qJSh3sgVQ14QnIXaBVE/1aOztapq4vB42cfOawPJm5tMIip7Lnk61dOfVEgxvAXexdQBocz8fNBcpre5dgX4Iir3MEhfflTF7cudWoKNrqBdgdaa7T5f2tbXyc6lTNpVY94f1rZ+JL9pK5wZIFTThqZnhLcStLP6N1nEVC5Dnvo3832Ve/t0USct/3HAGoIRw7qFvVuHXrVjXpmbOkWceUvmv+vmtIi3UvzClpglBZvGpfOa9FXqxjL+L30cUSrXuwVrUsXd/c8RqldqzUBnLRRDoX9PvxZJD308kl78s2Lq7yzvvo4PdDEBNgGncyR0wYvM4Kgi/ZuXKTjnzOi1JNDo0Wb3K8aOTkM8ShUuppa5fGN998YzZAGnP2LkGp9ok0fDVKSi6D1yEJinRC0iHl9tWva1QU7owtkqI76tpOWh8Ho5MPM/jFAQdmBh1ynlolxRoM1Rwn17HPjLP6LpKq0Bq5FKhyrPWe/J3Pzebr8+nfr1ZFyV0P/9Y1g9pdLFxLFn6ffYnSku/Bsr/x8blkA9ZvuFS52VdxyX0vloXs0MtSQlS63zKWvARzEyul43PqCbbQx0YbreyXm1CS97FsXJydUavqpaxc8lo/LsnMlSMmbPHSx/Bx+9q5OFtnLeZUEwtLHSAt3uT6opGTLwh8Y88VZWSIevL7778n6skff/yR7LfU3iUo1T7hc1rxJ7rBLQXIA6Pt6+PHj9WdhN7Or6Xjmdk3do5znZ6sk45S4k54P35vi4zIsbuqJhpzA+jScugZ3pIfnhcZ7JUsRLo2Ruk7Wa1W2c8wN9jV36EgF4C+xMpVup4cFli5SqfZC9a5a68rd84lCtKcApX7HTWs+6B0vtx9U/pv5cjL3P227z1Xe69l/jvVVi6BPsb6jUrtmW7v9ESPsUwuJkdC9CSSnLMwOVXTLxT7nCWZuQCbmGj1RPpQIO1btZ1LUGvnytU62yVbl+Ds7Cw5Vo9ZxBXS6pt8nmjk5JpiLu6Eb9hSur1cMcZShVYmKKyeaPBsCjdSOfWEa5/wLA7Hn1gERWaHrEa75M9Vz2c7C/26lGpYxaGYx7OKomukyLkEHBzPS6lz1tDHZgaIxYFHCaXjQIMWXpYeM7c/X2fNIH1uBpcHeblr08fp911CLHKfsRaHsHLNDcgPgUNd35LvteY8SxUwvY/+bLJvLs2xwt52SZ3+2brnapfae01f59w13rx5M6dyTfY9lHqCLbLvI+22FeDO582pJcA08D1cn7zv4r6mtI885mqZ5IiJOA84zkS2MzG5d+9e0jfX2rm49plGydJVo5rMYWkwfLN0HTcaOWmIsNQTsXaxesL4448/svYunk1hPHjwwPMszMuXL6OEzASFiUqJoEgjzOu48WaCYnQEOxEUCWrMZfLScShyPJOWXOwJd5Cyn9Xh5tQUo2NepJoUZqDNwSAfuxR6dvZAM7+zaXN9JlDe+3E2PDcjLtedO854L/PYzHVNsMTOVcJqtRr4v5Tbh1+r/9hBlqXXoFH6ruT4mu8lt77m+JxatvT31utK/3uJXZkjDleBpeqKdbz3dUpuqV0rTa4ILPuWnhjS/1Vu03NqiRX4ztv1/tajbOe4lNzjEmICjJbor776yus4E2BMTsPE5P79+16nDWbVRNu5uPZZSTWZIyNaNQGapetLQyMnXxhK1i6NWvWkBG4crcaKM3dpj6uOP6nJ4GWtY4Kit+9SSV5nXbEICnd8PMuWIy2lzpHPx5atnJpSQ0SWqiY1dprcsZe1zMUulFQQPkducMjvYR1bOo7PL8/Vd1+tpNy6dau47xxyn/3k5MT8XDVkYm6RfWvJTu5aaj9fjVIi62ZPaBxbuif2seBZ/xPrs5cI/FXcd5n12c+ba2t2UU8sOxe9ZmvXLCnRAe/ej/GBlloi55RHq2+Q7db+/CjbpRJ8aV9NTAQ5YiLPNTGxSIqA+2ZRSv76669ENcnZuf7888/kXPuqJjlLV8Pni0ZOrjn07MC+1q7vvvvO6yJIOfVECEpJPdGQWRdWT+bsXRZBsRre3DodJM/bM3avbCciwfRs5eJUwwIr3bCecbNUFK2aIDMo49dzVqza2cUS5t7j5s2bF5bVaQ48SMtVNecBVClDl/f5wd3SzEOaLOSUGBm4Wsdb72X9VnMEgAf7c2TDgnXMHBnU++7yvtZ1WJ9p7rOV/uO5/4v1Gax11n20NHmB9d+0yEfueCbNl4FadbPUZiw5Zm4fJiT6P2CRD4uUyDlyk0vhfZP+wXufJEiRaxPlgwLhfUkNkXMKMbl582Z2X4uYlDJ0yfMSMamxc2liwqqJtnM9fvzYI4NDqiY18SaWBZ4tXT/88EPxehquBo2cfOFYqp7kqsbvGhxfY+/al6BYWbx4e8buZXYM0nkIIdHH5Gxe0mmVVBTuEAFbNbHW0+HmLCO/5n0ZxnGzdSIY1jGXsZSsV4K5Ad7cOeYsK9agsMbuJsdmfg9zoCn7zykQS1FDMtRgbtFvfXp66k9OThYR2Friw+D35Gu0zsm/n3rfuK/+TvW+1vG73kPWZ9DnmUPItrdzzMjcvbb03DwxYsRizR6T21crxyVCQu1skZRYSUoQvnRskbyXbKtVS6Tf8H6r2Ot9mJhI4hZ+H+DyiIm2c+kA+BcvXiSqCdu5lqgmNaipbaLjTZql6/qjkZMvEHPeTR178u2333qdVlirJ0A5OJ4bzFp71z4ERQfJa4KiG319vKzS67mD0ftI5wSk6YaBaXrJcIjZEepgTGvmTxbZn7flOvS5Yo85LFFmLqLuQg41lpa5+IG5c/DxmUFTcQAs5yupINZ1CUpKQe795Lja7fo6Ssvp6am/c+fOot94H1JTumb92XKqSUZJyl7v3G+yZHuODFn/0+wF+WXWST7mkEvp+kqobTsYq9UqqU8i+5Z+Q9CHL7Wh3tukRF1roozwfjpFsBynLb58Hnk00gNnt/FxwNUQEysIXhMTVk3+/PPPRDX573//C8Zc+mBLNdHY19LVAuGvBxo5ucYQuXJfa9eTJ098LmuXhV2C4zXm7F0cf7ILQeEGXK+T1Ivc+OfSNUJ1MJY0Dxq4WcdZKoq2elkdKXew0pHKen2M3iYdpu6QeX8YHb61nVEz+3kZCsqcJ9+6Vv5eas4xR2xyM+al99Sfwfp9LBJSQzBy23PfIQ26Fg085Vi2u1iQffT7Lnk/+S6s8/D3s9QyZl0T33uCGqVF9iv9/vo9LczdN7VK0kXfezvcq8XrLSkoc+eySIf6Xb33dluaUVcmpMSqWyLbtVrChRY5Xb08MvnQE1262CIfV0NMrFjMWmIix83FmegA+OfPnyeqibZzlSYsa/DkyRO/1NK1RDWptXQ556rP2XAYNHJy5Lgolr+vepKrHL/E3lVDUKQB5YC9XQkKN+6aoOQC5uWU8lpv43W8H73OqigykMgUcyx2vNzp5jplJirW4I3fy1qWEpfLwpy9LFxbMaC6Zrt1fvmeDxEMnXtv6z1zuHPnTnFAO6dyLB3Ua2IhBMRaDoW5ayx9B9axt2/fnv3/qHNkYzlqfuec7c/a9xA1ao4Rc21Jzqao2xhty9IKyVzbqP8POtjd+3I7rZWRkloihX7D8fDeT4iJqCVWFXg5rpaYWGn254LfhZjkqsBrOxcwBsFrYjJn57oK1UTHmzTV5PqgkZMvDCX1RK+z1JND2rty8SclgqIb2CUEhRv0XQiKtc3aT2bDeB3vX+r8jOMmisuSzhhGhyz7lFAaTATfeXGwcVHqydx5w7XvNQNdsz333hasfXPqgTVwnstcNWdRqlU4jg216szS7z63f4m0GPeUGeB/+/bt6v/GLv/Pmv/vRdx3h1hKcVJiOdXQZKTwe3jv6yZrON7PanNzpMT7VBmpUUv4OQCTmIjN2FJO9iEmXP1d1snzV69eZYmJhmXn0gHw2s51CJRUE8bS+iYN1wONnBw5amXHWmtXCdraZakn/HpXe5fVgAIpWdExKJdBUHLFGr33ntI7Jvtb+xXy28d1MtsGpLYBGINJtrQsnTWUDrYUPJrr+HOYIyayHBo1hCeXZpfPse975L4/a2C6i2XK+h4zA7T4ftYgnt+7hnwcC0mpvY4a4qIxZ3XLwfrfLD1e75uxh1Vd3xyBOcaFP1/uuveJG6pRj637hdvnOVICasNr1BId+G4RE+lHmJjcunXL70NMuMgikFqic8REUGPnAtIgeI2lqolVY02DJ1Z3sXRp1aRl6TpuNHJyzWGlyZuD3OR6VqJGPbGC4wW19i4AWYLC6/n5ZRCUXDV5nu2S01pFHfXMGZBVUWLnyCRFOlDOLiPn1scD80RF78MddK5Gyr7E5SpRm0p1LtNV6TvIpf2VpQa5OAohE7kA8l0G40u28365GA/139xpsc6x1A6262fN/U6UqWlCInLqTI6w5JSuGsi+NfEl+/wHrwJL25jcfakJh554yRGSUnuqYwGZlGgCwsfOqSU68D1HTLwfJ8ekP9IFFpcQE8vOBZSJyT52rlIQfA30xGhNhq457DI2ajgeNHJyDbCrT3IXudNST0r2rlztE2BKSEoB8rUERZ5fBEHR1eS1F1g6Ie5g5Py8XdZZKoruFHMkRXeserDF54BBVPh4KwB0blBgkZd9g473WZaklS0MbopBy1bwc27JBU5bxEIP9Gu+r9zgmlJRm9/HLkHqOcKRIwsycNsFfCwTkiX/hV2JSem4mt9HE0W9b+n+ODk5MUnLSaH+zJxaU1JeLgLhMyxuBwQzpCGr7s4dN6egQP1QlhKdC3YH8hNMct6SWqID3zUx4QkuJibe+wkZ2YeYcAC8BSYmgl3tXNrWrVUS7cDQqokQE548zakmu1q6dlBNdnqfht3RyMlnhJKkqWXQJeqJRq5yvLZ3AWWCwo1qCbwfPz80QQHSavIfPnyYqCnaMwzAtINZKgoyJIULOvKMneWRRgVRkWNyHbYmHjUDjjm1wVoEq9Uqu9Sg0mo1W+9kyeexvo+lVprM+ybXWRow7zLIlu1zA/6lKoXedxeCAgD7BMzXfq7csaXzMrQdrvSblv6PSz9fxX98ckwuY9whFiYjVnsiyz7nL2FOQVGfG2q/LCGxsibyfjrY3Tj/RCHh56yW1AS+y7l1DGSOmHjv/VJiIvvMBcADF2vnAqZuDD0huit4/NMC4a8/Gjm5Bphj+SX58jLVE2BLUFg9AcqKCTeuJeLCVWt5264EhZ+XCIrOnqKzreQCG3NSP4wOjgo6xg5Sd6rcYZeICtdRgeqILdTMYO4yUwoANYOX0gDI+90K8Vmfy5q1Xvo++nj+nvV76/13jeXIHSf/vdJ3uyTOpIZsaFJRc4y+15dCiPs+hGwXAjj3Xvp3zwyYi/8TwWq1MoPrZZs+X+le2he7kI4ligqrIPx+VttT+kyqLTX3LbWD+n+RIyVWrIm8f+55Tf+giQmwJSB8PiYjpTomwLbvLBGTUgB8jpgIDmnnqlVNGPvWNdFosSbXA42cXBPUMv8lOb5L6ok1m8EERRqZXQjKLvYuzuClt+1CUPg5ExTvPcehxM5GsqfoAlqlmTF5D5b9OW4FqsPjIo5zaop07NqSU+qgETppHhRo6O18rCyleJV9bB/8vksGSTmPf83MrMA6Xtk/FmVIsrCr3cgiIUuOZVtKDqenp1X7yb6np6d+GAb/8eNH6IVRdcIMbty4UUUeStddUloOFaPjfX0ig1xMSwkl8iLbc9dQsxzivqXPt5OiMjeBYlkP9TFzEzP8XVsxJZqU5Cy5ujYJP4fqEwBbWac+Ja6bIyC559xnHpKYXISdq1Q/jVFT22SXiddGTK4PGjn5AiA3cW3WLgs12TQYlsWLUWvv4m06qwhvOxRB0c8BTPLO13qKpRPSsSrc0YFICnecTFK4s5RjNVExzpd0qrqDVvslnfmSQYo1GMmRl6XLCRXG23XwZKkYvMyloq053sIu663z546jgVOWgPB/rYak8GxvDWRfvewDPg9ff2nf0vYcDmkP2/U39X7+/1W6FkYpDbKFQ9iyKu7f4gRI7ppyCRPmyIh8tzWERLbJ/ZMjK6yA6zbee9vClYtJLMWXQBrvhc8vg5gIlti5eLJSoInJd999l0yC7qOalCxdDdcTjZxcEyyxdh2DegJMG6xd7F1Amnud99OvawgKe3W1b1fbveQ5qyjSIfFzKxsLkGb00iRFjqfr98BUMYHqPLkD5Y7a8M1bA4asxQvApKO3ljnl5VAoFUHU7z13zXODu7kB2iEDsOX3rH0f3j438K8hBnMDev6P7ks0amERmxpiUtq3RG7mPlfuPljyfdRa6uTcOWVO/uc5dVD+N9ScFHHR923pPWvv2dx3VyIjHEPC59CEZK5NlW1WW11LSnTbL8fPxZfwvvL8zp075vOvvvrK70pMACwiJrvYuXRGz1ycqoWmmjQAjZxcK+wT1HVI9aSmOKPgEPYuLtAIbBvvXS1enOUkl/HEe59UlqfL8sBUOaF9zNmzJSQlp5jAmOWT7TWqSm4AHjr7qpENMAY0W+cCkZd9kTu/vvYlQd2lc80N2HYhKPJ78fvU7M/QA+yaQXnNIL9EPqiej5f/76Eh5yViH5cSMakhTXNqytz5rVgafR/yf9Dadw5LyUvuFuX/7RyBqZl8KN3XvOx6HrmOuXZC2hp9vHxmTUb4t+C2U5MOI54kaVtLKrf33kyMokmJ7KvrYNF7FeNL4o7e+7dv3wLYEhN5rgPfvfeTrFxzKYMF+xITYDc7V1NNGubQyMk1wg8//OBLBGXXG3OpesLgGZHffvttop7sY+/iXOuaoOwTg1IiKHIeVk54PYCJcsLvr2fTvPezJEW/D3d6udk90MC3RlXJBaLWDDQWEpi9l6WZjmoGXvKZS9e9TwwC/x78nvo43p4bRNcMvvm/NXcOJht6yZEP+Z8K9iUpTEZy55HseKXj9fXnrGs54lZC6few/v7Wf04nt7CwK3nR90Vu8K6O2VspsdoIISm7nvPk5GT2vpX9cteiyYj3U0Iiv0mpHeW2LaeaeJ/aeHlfuY/0vvxcv9fS+JIcMeHnnC64tpbJvsSkxs6loYkJo6kmDYJGTj5TWNauGvXEahy4ISmpJ4BNUHa1dz148MAvJSi1hRqFlMiMVG0nAWASLG91RktIij5WD7ByREU6Zhizgrqj5g5eBgSlwQVbMWpnSi9TNbHed458oEBAtP3D2i7fs3UNgjkiUquE1Kofst26JiYCuUG/wCINFlnQJKN2KSFHSmrIDO9n/R6CWjKX+32s9SVrpaWy8P+ghH2Ul5NCGuRdlrl7eh8lpSY5h9yz+rvlz2ipWjUTO7nJoZLt1gp2BwC2cHFfQcdO1uv3BVLrlt5/LlXwHDHx3vuLJiaWnWsuCP5QGbouSjVxzjVicwVw6T3UcEg454rbvfflHTL4z3/+43744Yfs9h9//NEBwPfffz/Z9tNPPzkAePbs2WTbzz//7ADg6dOnyfpffvnFPXnyJFn366+/OgD47rvvAAC//fZb8llWq1Xy+l//+hf++OOPZF3Xdc56/tdff7lHjx7F/V6+fOkePnyYvP7666/j61evXrkHDx7E169fv3b3798HALx588YBwL1795LnAPD27Vv31VdfAQDevXvnAOCrr76Kz+/cuYP379/H63LhB33//r27c+dOXC1Pbt++jQ8fPkz2B4CPHz+6mzdvAgA+ffrkAODmzZv4+PGjA4Bbt27F57KP7K+P0etu3LgBADg7O4vHyzrZh9fpfa3tpf0slPazzssIg4YIsltUQx+jz6n3sbZTJrXZ4619+HjJWsXrZL1eV9qft5FnfQKVmnTnffT+jCXH1oD/77du3Vp8bO6Y0nl5G5DeT0B6v+j7tbS+dB5g/t4LmL3X3FynUrlPDaz2xILcB7vct9Zxc+2BbNf3ChWyTdbp/RRxKJEKgIgFkRIwKeH7YgkpKT1nGxewLPAdsImJPF9KTPT7A7sTE0s12afo4gJL185tF5OTNl6+PDRycoG4KnICbAmKRU6APEERcgKkBOWXX35xAMAERcgJYBOUb7/9Fr///nvy+fq+z5IT/XqOoADTTphf5wiKvGaCAqSkhJ/r8+aegwYWmpTwAGmOpFifSxMVa50mKkB+cJEjLIxaUiL7zhGQJTAGCFVYQh6s7bucg1PnLiEiu5CQGnJR891xauxavH//ftH+Jdy+fXuv40uDbyb7uW1z2637qna93lY6TmBNLuT2sY5fcp7ScYyl52DMTQLMHWMda90vFhkJmKwrERLrNfYjJcnxS4lJTi0BjpeYAGncqdi9mZyI68KKNckRE2AkJ5adS8hJhWrSyMk1QyMnF4iLIifA1agnQJmgaPVkKUF58eKFe/z4cdx2FQQFsFWUHClhteT27dum0gLsRlKsz5cjKnK8XqcHHjLoyJGJ0uCndL5DojQDWxrsWAMYfcwugyBdu+MQBEW86xpcT2f6SbaYIyC15IMHWscOuXf0/cGoUVOWbOf3qrnnlmwrnZNRc7/pfZbewxqHuqfn7jWNufu30C5M1jOhiDup+0bfJ/qe5P11ravcObGQlLBCotWSnI1LXgNTYlIiXTXpgjURORQxAS5ONam0c+000NWWrjZevjy0mJPPFDVV45fEnli+UK598uuvv07SBVoZvErZux49euS52NPDhw/9ixcv4usHDx543ViWGuN79+4lMSh61un169cxDuWrr77yb9++rQqW5+fv378HPweQBDvKNvb+y2sAZnAlMA2wlPNY2ZysDE2yTs736dOnONNYE1eRW+R8ck7zRHuC30MvuWspXc9cLMC+GbBKGaRu3LiRDeS2jtExSZnvJ/6fLPB/rASJ9bh165bXyzAMV7ZY11MKlp/7TjjDUu32UjwL37MatdtqsrJZ/3GGdS+XYl1y57yoezp3ry1tT3JxJbSY7aLVfurfmH9bfU/qdpvvTR1jwtci71vzPJeNq1Tx3crIpc+tXx+CmOi++6KJCWOXIPiG641GTq4p5jJ37Yq5QLQl2buAafaOuexdcwQFmDaaVqMsgfJCUHKB8vw6l81LdyhMPvi55K4XksLHWJ2dTkvp/TgomSMqcj7dKVvrLLICNSgAUCQuGoWBwt5L7QBJrrc2EHkuk9PSDFjWdis4PUdEuG6CRu43F9QQEE08cmTg3bt3MbWp4Pbt28lyEdDvYb2XXFuJyJS+p7nvyNrOxESD79nc71wiqjUZw3L76DbC+p8zrPujhIu4p2VSJPee+hpL16AD1fV3k2sP5wgJH8f2Ld6fSQm/puubtPX8nLM/WkHvuWxctYHvfD45J78+BDHhvrtETDSsAs4WMdEoTZ4uVE0ariGaresCcZG2LuDyY0+Ay7F3AVOLFzC1OOlj9D61gfLW66WxKBw8rwPjoQJdLYuXZVvJBeTq8wHTgHrrGpdsy2FfywidZ3afnM2jhFJgee0+S86Rs1/pwQHvawWal6xVc9tlgC61eSwIiWbk9rf2vQywJTIHSkRR3P/OnTv6HkyQu19K1rA976Xsdsuquct7lOxkc5i7rxlL4svmYrZysO4f4zpMa6R1n8k6bcHk15bNi8/Dr+Wey12vJh/W81ztEqAuGxcwjS+xroWJxmUQk7k4E2A/OxewEzlZ3KZZWbraePny0MjJBaJm7HfRBGUXcgLkY0+AcvYuoI6gzGXvAuoIinVcLUEB0tgT/doiKPo1kxKd3csgKQANUiySAtj++lLmIGuQlRt8FQiPiaX7Hxo1gxQLuViPJfuIslE6RylI3SIVJYJirRcsJSD7EI/Se1wWmIRozJGS3HY5Z4605Ab/uXtpbhuwvX9m7p3Z+2ruPYDdM3SVYmAuCjX3pqDm/s+R91pCAkyJjBVfoknJu3fvJvcTX+/t27c930s5kqLVEmCb9p5fW2oJgGwNE8Gcy+BYiAlwYbEmgkZOrhkaOblAHAM5kUvJbbio4HhgPntXDUGx1tUQlFK64devXzsA2FdFAXAwkgLYwbi5QOC5NKd6/5qA4poA3auAlaK3FnODmzkCUpt+N/c+SwgKUCYheiBUs09u313UEQ7WPQTkHqqFRTpqlBTZp3S8RVhK98zc/VTaXkv4c/eyfp854mKhVq25aOTUD42a5A05MiLPrYxbufPr10tIiX6dC3q/SLUEOA5iAsxn5wIuXDUBFpKTXG2TNl6+PDRycoG4DHIib1XaeFHqCXB1BAWYkpR96qEA9SoKkK+LAiAhKfzauuYPHz4U1ZO5dYI5smIdo89Z2u8YoElCbZapXGYsxhyJOcQMLm/Tgx3GnAKyD0lhcGzVMUOrlhq7kJbSdt6mSUvpHpzbPnesYC71MO+z5F7dlcjUgLID7vR/qs0cx22AdU/nJjKWEBJeVyIlcyRFZ9/KEZNDqyU6+F1fF3AxMSZCTnLEBJgnJzrO5JhUE6CRk8tEIycXiFql/SqtXcCWoFjkBNjf3gVcLEHR6Yat/eZsXsCoogApKSmpKMB24GSpKECZpOjrApYRldJ6oDzAsWZMlw5alhbNK2FpKltLyaiZfZ2bpa1JwTtHUnKDrJwiUiIiS0mKQA+IStd7EccDKaHYBTWqylLSoq1ivL20zdrOpGVpTZVdJwmWKpu7EJgcdp3E2KWmjqWAWCil9M5NZOxLSHLrapUTSbqytNI7gJ3UEmu/YyUmwHGrJkAjJ5eJRk4uEJdFTuTtdt1eUk+ALUGpVU+A+erxtQQF2F1FWWLzApapKEBaXR6oIymyTg98VMV5AHVEhdcLaus0CKwBzqHsHsbgaqfGpjRIqalLYl3DPgHotQHqQEoqcmRjTgnR27W9qoZA6FncffHmzZudj7179+5e7833Wm67PJ8jLUtJSelYYD/SYu1Tcx7BPrbM2nt+X6Izp3wwau9tq13J1QvSNs0cIQGm950e5C8lKbVqibZwAbupJZeVlcsiJkCdnQu4cNUEaOTkWqKRkwvEkhjFY1ZPgOMjKFaw/JyKMkdQgMOSFHmds5BYsTM1RAWon5ndZUZ2VyyNUdknG5dGaYBS2n9fErJLgHotSQHqVAz2s2cvRkHP4B477t27F1XLHGpJy1LCcojtc6QF2I2U7KFozO0ScVGxZyXlQyM3sZGL59L7WCSlhpDUEBBrnSYlwJSIvH79em8LF1Cnllj7XSdiAly9agI0cnKZaOTkArE0gcoBFJSd1ZO57UvjT4DdCAowTTMsOJSKorfPqSjWMbuQFKDe4iX71BAVwS5VsGtxGXEoS5WVHHGojU2xZlAt1JKQmgxZuUEQME8yaknIIYiHrkh9EbDIxlJVZY60lAhJzfZaUpLLLjZ3PLCcuNSSG0bNPX+VsWZL4snmElgU9pmsq7VtAWUCklu3q1qiLVz7qCXA1RETYJ6cWPVMjlE1ARo5uUw0cnKBuG7kZFf1BNgt/gTIE5R9VZSlNi/rmBqSol/XkhQgn/a0lqgISoQFKNdusPYFDhtTsgtqs2Tx/hq1akopOJ2hU4Na23PnyVmzSkSkRELevHlTrZTIIEhwXdQSCzoWLAernWDso7IA9aSkJiVyaR8hLnP3N79eeq9rXMa9vyv50MfOERVdjwSwSUUtIbHWWZZJKxMXkKolQEpM9rFw5a7VUlWuGzEBjkM1ARo5uUw0cnKB2CX1/JdKUAAcXEVZWhMFsK1ec6qJtY9FUoB0sLMrUQHKZIUPn9uh9B7HhCVkZY6AAPMB5vsoJbxPTXzIHBGxBhgMPSNbA01YgNFacgzQkwJAmZDUkJYaa9jcvbAvaZF95u7dQxEXxmWQkV3jzA5BViwiIqghGaX1FgFZSkr49ZxassTCVauWWOsOSUyA/e1cwPGqJkAjJ5eJRk4uELuO+fYkKDXH7kVgLpug5FSU58+fu2+++SZZtwtBsfazjqtZN0dSgOkAR2c2yhGVUoG50jVq3L59u6oa97EiNyNqoaa+x9w+NXatXLC5Jh1ziskcEalJaayJxy6kgwdOFwnJlrcUOi7M2qeWsAC2xYxRo7TMZRibIyU1hKTmPIxS/ZZDYKkVbF81tOa+v3Xrln///r25zbp/coroEkICpJMDOVICTImJvqaaYorAMlJirb8oYiKkBLCJCXB8qgnQyMmxoZGTC8Q+E9IXTFD2JjCHIChAvc0LqFdRasiHtd+uhMRaZ8WkAHnlJEdUcu9Xsw3YEhFBrjJ2AZdGYGSgnxtU5JCzY5T25/fLbc/tY5GQnBoyt8+cNWuOiNy9e9fXEo8S2RA7yTFCq5iCHKmZIy06uUXpvQ8VhL8vaRHUKpy1JKcCF3b/70o8BDX3fUnhXEpIgPSezsV1LSElNWrJEgsXUKeWAJdDTIDrYecSNHJyXGjk5AKxr1vm2AlKaftFERTAJimHIii5/Q5FUoB5oiLbLKJSo56UKmJrCHnZgbhcCmqUgl2PmRvgLMmUNbefpN7NbZ+75jlFBZhm+qmBDrwV/P3339Xn2AU63quEV69eZf+bVrY9fl1rD1tCWoD5mJYaIlGzz6GJiz63PD8AkdkbuxYTlf12sWJaxKO0vqSS8PoSKQHqgutrs3Dl9s2tP0ZiAjRy0pCikZMLxCGs/HsQlEOQj5p9LoSgAMtVlF2zeS3Zbx+SAqSDIGA/oiKoISyyH+O6WbvmBiD7HDNHDmoLE3L9jxJRkUGOhTkicu/ePV9DQHLEQ1BDQKxZ20Pi5cuXxf9gLYlhAmOpLbuSFsEhYlrm7mNBLdFYSkiOjYzUYk7t1CjFjvE9eWhCotdbpKRGLbkIC5dgs9lM1v/rX//yXzoxARo5OTY0cnKBuGJyAhxGPdnrPBZBAeriUIDlKso+BOV//ud/8NdffyXrHz58iL///ntnkmIpJ3NEBSjbvErbBHO1GGqQq89yKNTGdpSOX3JMbvChUaO8zCkher8cGZmzZtUQERnsHIJs/PXXX7PnOCQePny4+BhNaHIERghLzhoG2PYwTVzmCMkhYlpqiEstuREcItFFTYrkXVATC1ZCTVIKIB/zpbdZli1g3rbF6wQ1pASYr9ye26+0b26bVksEx0pMgC05uSxiAjRycmxo5OQCcagkSEegntTsd2EEBbhcFWVfkmKtzxGSGqICzA9MSsqLhUOQl4vGEvJRGoTssy9QZ6maU0NqzjVHRO7fv+8PpXaUSMhFqyU1EAKylLzIcSXFZY60lIL0hbhcRuYwoJ6QLCUujCUB9peFpbFku8R9HZqQANPYrhpSsiSu5Pnz53j06NHeagmwOzGxMnIJlhIT4GCqyd5tViMnx4VGTi4QR0BOgCMiKEC+UKNgjqSsVquDE5THjx/j//v//r8qkgLUE5LcujmiordZg5ga9YT3s7DrYOYqUKt66P01cpYNwVw63loS8vr169n99iUjMqCpUTtqCMeLFy+K2y1bya7g++rRo0c7n6eWxFh1jRi5uBZdnDV3/Bxpqa3PskRp+f/bu7vcOoquDcOPP74BAEoURWIwTILxRB5PJuEJMApQUBSC4BzJ7wEULrfrZ9Vvr96+ryOU2M4m8S7X3VVdLfW9h69wdHhK6mb10scefy0XI5Jty9bx93JBItmPLl51X4mUXy2RpL///vvF58RxcmaYSG2rJvf39/rw4QNxcmOIk4UuFCczP255oEjpSEkdOfz+/Xt9/vy5O1LevHkjScORknqgo2QLlfj3a3vaU1onMLO+TkptG5Rl8mG5ShorRUJp8pH6/SPLqopkCxEpvzXr22+/faxFSMuKRypEZsbHLOHhqqmLByW1G9al+iqL5Ub8Hass8cdJ9XCRxuLl+DVKRseE2jN+SqwXIKT0GJC6eT3+9cAaJKlVEml/lEj21ZIghEmIEul1hYlEnHhDnCw08QLV6L+Tu0CRnkfKMVCkvq1eLU+WD89I+fLly7Pfy02Icispkn3VRKqHilQ/Pai2DSxmmWRIvlZSSjeuHtVWKGoBkvu448dbju1tuUdESsdIbUUk/H5tpUNqD44vX768+LXcNpJZLCFRY10NqP1ZuRv044AZWWWxBItkPz2sZRzIGdkStlLraqlkuxCRev9btmxJtm1bgacokdKrJZK/MJFs27nu7+8liTi5UcTJQheMk5aP3RIo0j+R0hooksyrKKsjpfTrllCRbJOV40Qlp2cCc6bSVc+cXICkPj/3sbkYaT2y17IqEv47FSSWGBmJkNXxMeL4kNXje7Qkt13zqLY1rHSiWIiWWdvCpLYYqX186nOv9v6PtV6IkOoXI1K/3xsk3333XXKF8/vvv3/8/fffn/3amzdvHlMXA3Lx8fnzZ719+zb5e6Uoya2WSP+ESRwlkj1MWp/8HhtdNZkdJhJx4g1xspCjOJEcB4o0Fim5p8vnVlHev38vSS9CpTVSpPb7Ukq/FyYvrbFS+1jL59TMmtBY7teQ6qsYrZ9f+7zSZESqh4j1xKzUQ9Zyv1/bepWa2MRGoqM0EZopvBf//TO7v8dy790US7TkgiQOmNTHHLeIpaLFGixS33Naah9b0zJOrBwXahcggtYxoXYxovT+b1klCe/V0SiZvVIipVdLpOdhEkeJ5C9MpL2rJhJxshNxstDMOJGG3xg9L8byOcWPqT1J/vhrIVJygSKlI6UUKFJ6FSWIJ0WlK7W1/e+5LSO9T3gvxYrUFiwlPROYlUqTjdFokcqTkOAYI8dJSc+pWaVVkeAYJLUYGV31sN4zc4b4PRqzRkz8Xq5Fi+UG/VSMHFdbLMccjzxUMrCOCSkjqy+7tbyvW8eG2jjQEySS7yiR0qslUj5MrNu4pHKY5KJEOjdMJOLEI+JkocmHouzc2tX6eVMDRapHSilQpHykSM9DpXTltjS5KYVKaV97KUb++uuvO+szGXKTk6MVqyizjW7RCo7bsErxEatNQizbsaT6qVmpG9bjGEltzbJsv/r8+fOLXxtd9Xj//v2jJOVO+5khfk9KLy8gtDiGTC1g3r17Z1plOa6KpsIlDpLU1jDLfSySbWtYSsu4MCNCVo8dlhWTlmgJrBclSuNA6dCJ3Nat8N/xezm8P1Pv3d1RIj2FSWm1RHoZJiFKpP4wkWxxEoeJRJzcOuJkIWdxIi0KlIeHh7sff/yx+AV+/vnnO0nqiZRSoEgvb5jPRUppMlSa3NSuwJa2iZRCJffslKAWK1JfsFitupo6MrGQ7NGRUpp8BCFGchOR3lOzSqsiQS1G4snMjG1XOyKkx/G9GrNETGrVpRYsX79+vZOeLjzk1FZZarFy/Jgj65HHtbFBst/n0sPr+HDUGyNSX5BI14sSqX8bl/Q6wkQiTnYiThaaHSfSKVu7TJ/78PBwJ0mlSOkNFCkfKSFQpOeREgeKNCdSpPre9tLKSO2koNqJQ5YnXpfU9rePsk52aqdetcZHvAWrFh5HtclH6Z6QWO8zQsLEpbQ9y3r/x6dPn/7773fv3g0P7D/88MOzr5G7qbbV8b0pvVzptOqNmNx9ZymWaAnBMrIlrPTxpWCJ9YwRvePC7Ish0vyxIVZbIQ1y27WCUkSEKEkFSRCHSXif/vbbby++Vuk5JZL0yy+//HdxIaUUJVJ+tUSac39JLUqkvjCRiJPXgDhZaEWcSLcRKEEqVFojJQ4UqT9SJPuWL6m+NaQUG6UTvyyff2RZZRnVMokZmUTErBMKi9qkQ8o/rTkYPTFrVoyUrqS2OAZIMCtEWqXC5agWMiOrLtZjjb9+/Xo3EiuB5cb70udao0Wq35w/qjdyZowVlmcI5dTGhdqYkAoSKR8l8YWDnigZWSmRylEiPYXJytUSqe8+E+m8MJGIk52Ik4WcxsmzrzX7cy2BItUjpRYoUv7hjUGIFMuV2tr+99qV1tFVEUusWL6ORemG3LP0xEdt+5VF7YbwECMt4XFUu2l9ZYyk4qM1POInR8dKE6Dg119/vbMER6va18wFTM99LrkjyI9qY4Dlpvsjyxax0ue1xEtN7z0xLXKRMePiRMt4URsXcje3S8+jJLVKEsRhUtteWToOOKhFiTRntUTKh4klSiQ3YSJJxIlTxMlCq+JEOnX1pPr5IVCktlUUyR4puaOHj4EizY0UqT5ZqU1SLEeZWmMlCBOX0j0ss8WTlRmTh1htu1Ur66lUtauoM07MsrwWS4xYJixWuQCRbBEyIvWeTck96yhWipbSikvuVL8cywqLdRXGctN9zps3b5Jfo2ZFvBzlYmb2WCHZD63IsbwnS2ODNUikpyiJt2SloiRcWKi9x2srKZJ9tUQq3/QunRcm0rmrJhJxshNxstDKOJFuI1Ck/kiJA0WyR4rUHiq5SUttAmIJlWB2sNSUbsrdpTdAalstrCwx0hofPTetr46RUnwcrY4RC2uwHJUe1poyK1gsqyvWG+5T/vjjj7uWaAn+/PPPu5YVF+vXTP36jNAZjYyS+P4xy9erjQ2lm9stqyRBHCbxSuesKMkFidR2GpeUDhNrlPzL9LEew0QiTnYiThaaHCfS3NWTF1+v1cePH+9++umn7O/HgSKtiZRjoEhPkZKb4JRO95LSExbLRKUWIpbjS1tiJQhXT2MzI2a32c/esNxr0vpnjz6kcGaMpMJjJDCOT4hOKU14clLvVYvSM4+CUsyUVlws7/2YNVisW8Fi1pWW2DF0rGNGcBw7rjpu5E7Qa4kayzjx9u3bx1SMSG1BIj1FScvBE6Nbt2ItqyXSbYRJz1auGPPlfYiThVbHiTT2Zrm/v7/78OHD0AuqBYp0nUiRys9KCXJPno9ZQiWwPtVaap98lJy5cjJyJfTr16+me0AsLDHSG0ufPn1qOjXLuq9c6o8PS3jEeiKkV2+8SOXnIaVYV1gsp4hZxgOpLz6C2imBJZZtpK1aTx9rZT0lr0fLfWSlGJHag0TKR4mUDhPre762ShK0rpZIL8OkJUqs27ik5WEyY6V9xkuBAXGy0I44ka4ZKNL4TfPS80jJTW5atnvFZoWK5Spq6cn0JbUtIrMnJau1rHJY9ISF9XNGnxFi2ZbRGiOt8XG0M0ZqRmJFOi9YrLEStBxrfHQcN4LR8eNq44aUPkmv9SKG5b1fOm2rJ0ikl1ESr4aeGSXS8zBpXCmRGlYpvIeJRJzsRJwstCBOJMeBIklXiRSpfATxUZig1PaoW0IlsExGWldYrFJXU2vP6rAKe+NHj90tmbX16927d4+p4zyPasd7lrTcK9JylbT0+72RcZzAlKRO9CnJPd/IqnSCn2SLmZZgqd2AbxkTgm+++abrvVt77lLNqvFDGruR3yoeQ2atlgbW+8lKzyKR+oNEeh4lx+2ZM6Ik935uDZPWKGlZLZHWhcnoNq4j5sv7ECcL7YwTaTxQJGkkUkYCRTovUoLcAx2PrKEi2R4EF2uZfOSumsZmT0hWm32/Se/Xs8bI6IMKLXvIpZcx0nnPR/PfRWuAjBiNF8l2ut9R7eGugfW0MOsDJXuONY6lxo9YaSyxjB3S9caP42l6rYdZSLYLFqV7SCRbkPSckNdzP0lsdZT8q+lzVh0XPDtMJOJkJ+Jkod1xIvkJFGlPpFifNl+6JyVlRahI7bEi9W33iKUmImdMOuKJQ8+k4ci66lFj3Z61K0Sk9hjpCY+UnTFSszJWpLGLF4FldcUaK7EV4TI6jhyNnD7Ww/IA0x6WCxi1GJHGg0RKR0k8FvSMA7Vnlhw9PDx0RUnraol0rTCRiJOdiJOFFsWJtCFQgp5QiQNF8hUp0lioSPW96dZQifXsUS+ZPRHZpbaFokfvlizrcwak8ROzrBOQ3ghpiY7SxOVMqYMyYtaYsY4JQctpYdatYEctAZMbQ2K58cQydsSuOo70HOd9ZBk3LPeQtAZJastma5S0BknQEyY9USI9D5OzH65oxXx5H+JkoYVxIi3a3iW9DJSgJVRaAyUYvSelJVKC0vNSYrNvppfKE43Wq6XByHaPXWZt36o9yMyq5fkCI09Ml9pWRWox0nHfR9ffe+7BazPU3t8tcgFTCxfLSmusFizWWAlmRIs0bzzxfgFk9Cjvo97V01hvkJTuHxt5RkngLUqka4aJRJzsRJwsdFacSOsCRbJHyjFQpH2RItXvSUlZHSqS/VkKNb3xIrVfQY3+zN4/0qT0gLJRvduyRlZFZm7PKoXIzNWOlSFiNStYSqstrcEitW8FC1pPCDvKxctR6VTBViPjS4swFnkdWyxH/loecmoNEsn2JHdp2phw+SiR1oeJRJzsRJwstDhOpMWBIo1HSipQpL2RIrWHSss2j9a96KWJxoz96Tm7JhtWo0fxxkbvBwlaj/DM/Z71hnXrjauxGSFiDZDOG2KnyG33jPVEjHV8OKpd2JCexo2VD448soTLrAsiks9xZNZFDOtWztF7R1JSY4b1HpKYxyiRnsJkdpRIe8JEIk52Ik4W2hAn0smBItUjJRco0v5ICWoPdYydFSpSX6zEeq6Y9po9QbDqCZGe1ZAZx/euipHe1Y7eG19HWd/3VqWQmXUx46j3aOPeVZbY7BWX2OiYE5s5/py9irojSDasnG650f3o/v5+SZRI+8JEIk52Ik4W2hQn0oZAkdatokhjkSKVJyA9N9K23jQr2Y8klfpvnO1hfcp15nOnvY7MnztlxSOwbK+QbNuyRmOkJ0Sk+kSjFCKzVzpmhEiLWdEyEitSX7CMPodldLUlxbrV1GJmtKxivbBxVoxIbUEijUXJ4JHA0uCkf2WUSHvDRCJOdiJOFtoYJ9INBIrUNjlZvZqSEiYgIxONWds5jmYGzSwjsWENjaOWU7KC1hNyLKdmWW5W9xIilggZvXpa+fPN3/e9AdMzXsRqFzmkthVZyfbgSGlNuMRGxp3gjPFn9GJG0PMAxNrXXHXQRcuY0TtGeF8tkfaHiUSc7EScLLQ5TqRNgSKNn+i1OlKk64eKNGfSIK2bOKyaHLToPbI3Nus5IjP2g68KkrMDpMXqWOkdM4KeUDnq3Uoas0SLdP1wWT3OzIgRaU2Q9IwZgxcuXEdJcHd3t32sYr68D3Gy0AlxIm0MlGD02SgeQkXq33su2Z5MH1t9JbRVagLSEwzh67SeXlNjnRxYjNwbcrT6XpHaJGN025WXGKlpiZUUyxgye+yIjTyD5cgaLkdXCRlp7GJFzYwtnYH1VK2c3ueRSOmxY/TihcdTuFLOCBOJONmJOFnopDiRFj4DpSSOlN6nzM8MFWn8Cqn0NPEYnWDM2HNeszNoSnq2VknzIsR6Wpa09oqmZLtZvWVSkQuSq4TGTiPHmQcjp4aNrs7GVoZLcMUxqHesCUZO3ZuxvbPl9D1PQSKte8J7yVlhIhEnOxEnC50YJ9JJgSI9RUpvoBzNmGAEs/adz7gSuiNWghUThpWTglajR/dK6ycRMc8xcpxwSGsnHaOnAVqNHmsuzT3eeEa4WIJFOj9aRsef0bEmeh1LQyTwHiTS2Pixe4wIzgwTiTjZiThZ6OQ4kU4MFOmfScesiUUsnmSMnu5znGz03iDbchXUOqGQxicVXs1c2egxc/Ig5WNk5lG9M2MkNbmI7Zho5NRiJZgxtowEy4rnsMzaHpbTMvbk3MKYNDNEpLnPJZo1lqTGkRk3uafsGi+Ik9eDOFnIQZxIJwdK7TWMmBkpQTzhGDnJZ1WslHiaNLTER7AiQqQ5p2ZJcwMk9tpjpMYaK8FItKw87lzqe2ikNOcGfItbiJdVY49lHJF8xYg0bxx57WEiESc7EScLOYkTKRMHO//tV62iBGFSserhbjOvgI4+L6HFyolCzyQgdsaKiLT/xKzSTeszJg618JB8x8eoldvCrDfiz9oaNvO0sODs1ZaZY9DomCONh8is+DgaOfY35YaiRNp8ZHAO8+V9iJOFHMWJ5CBQSq9jllWREjw8PNytvPoZzLgK6t2qK5EtZt4bEqzYTpFy5dWQVUafw1RjiZWZRxsHvWPOUcsYVHIr49Ps7Z3S+hgJdowzhMlzzJf3IU4WchYnwYsXtft7YPUqSuA5VKQ5EwXvkwRrgEhrIyRYfXLWjhOzSlHyGoMkZ/RZTBazTxeMrbinJeeWx6KVY5A1RKR5D019RVEiOQoTiTjZiThZyGmcSA4CJbLlL2nF/SlHu1ZVanZPElp++B+duSoijW/R2nV879mThatLhcrqwzpSVsdKMCNaRsaks0KldSy6QoxI+1ZjpXPHmsOcyd3Yxnx5H+JkIcdxEniKFGlTqEh7YkXat13DqnIvjMvBIEwIZv6wL6k92PDMICFG5hh9cOyIXWNPrCVsSlaPV5kH4W79nl918EWrnRdCHAVJ4HKcY768D3Gy0AXiJPa0juroe2LXFjBp/TYwaWySsDtkZjrrimON5QnrOx9ueMZDzVqtODXn8fHx9MFy9vOZWsx8llOL0Wi54pi0656QHvF4NONp7T1WjzmGeZG7MS/wNDe6dcTJQheLk+CfO9Au8H0x44n0Rkv+IW9xYtASITEvqyLSnGcBeIqKhnHIzWtWw3tu10NlLVY/MDK2cntqz+ddfTxaeU9Iyur7RC46Bkm+xqFnrjAvuhXEyUIXjZPgMt8bZ27R0ORw8byy0hsewdlXInNmPZjM02RASo4/rl6fkZtISVl9OlhwZqwctY5RO6PFa4zs3JLlaRzqmAO5ee0pV5kT3YLLTECv6OJxElzme2TXTa8G0/7hjSf2XOMfqI+L/7crnZB1I1Fy5DpSYjsulmS2gbWcMrfsxv0Ox9fi4vt1xhar1eJxydM41Dn3cfP6c84eW16Ty0w8r+hG4kSSjz3hVo4i5YUZT6C+Cuv2hiNPE4ErRYnk/7SbCUzjkOOfay7HUevDJo+uOGadte1qJq9RIt1umEiux5WbQ5wsdEtx8q9Lfb/seM7BCGdXL5v1xkfM4wTgig839PpcgEUus4pScJkfDi3h4nHMahmnPI5HRxfaRmrh6v+hxvF4cnMuNdm8mhuMk/9cfSUl8BIqkv9YudUYCS4cJe5e1yZXX0UJLjOWxjzdBxO7tRgJvB20EXsNYSJdYiy5GcTJQrccJzFCZY2zYyX8kL/SD/BWBMnNIFSc+/jx493sMav1gslFxzK3r/nWbnivucD4cTOIk4VeS5w0cPcsldFYGTlT3lsMeTK4pzr7b2r593IaJO5e09Vd5KLKFV4j5nP7fn/NF0e8zFteA+JkIeIkK/1I2FfyvXil1Zua0Qd+pXiMg92IkXOFcGkZw29l/Gp5rot0vTGrxvPN5mdhPPrHrbzHr4A4WYg4qcr+Bb2m78srxQox0oYf6q/Ozf1MvYVYsY5btzwWWTFm5d3ae9uzmxtIPSFOzIiUiKdYmXEVMfHch5v/R+UH/Ot2kS1jW4T3/86xixhpx5hV9xrnI2chThYiTpoRKbg0fsAjRqTAO8YsO+Yh+/z/2S8AiIR3/osf6CH0GBzgET/gkXJ3d/dIoMAjxix4RpzAo0dlVlGIFHjDD3mUhO8PIgUeMF7hCogTeBUPoNmVFIlQwTn4IY8WRArOwliFqyFOcAXmUDF9MWIGg/hhj17x9w6hghUYn3B1xAmuZnjQzcTM5Q+HGPmBZJ0k9RzysPLvtff/uWdSyA98zHb8nhqJldHvT0LJZsU4UPq7Z9zBa3T5CZlnnNaF2eIfYlf9oeU9DG7h7xi3KXo45GW/L88MMIvj67vy3zXmYr68D3ECAAAAwIX/O/sFAAAAAIBEnAAAAABwgjgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALhAnAAAAABwgTgBAAAA4AJxAgAAAMAF4gQAAACAC8QJAAAAABeIEwAAAAAuECcAAAAAXCBOAAAAALjwP3rJhYpbpOZJAAAAAElFTkSuQmCC";
end;
D.s=function()local j=D.load("b");
local h,b=D.load("a"),j.workspace;
local K=j.storage;
local S=j.guiservice;
local o=j.custom_asset;
local t=math.floor;
local G,G=math.round,math.sin;
local i=math.cos;
local Y=math.tan;
local O=math.rad;
local T=math.huge;
local x=math.max;
local p=table.create;
local A=Color3.new(1,1,1);
local M={white=A};
M.hb_off=Vector2.new(5,0);
M.ht_off=Vector2.new(3,0);
M.ho_off=Vector2.new(0,1);
M.bb_off=Vector2.new(0,5);
M.bo_off=Vector2.new(1,0);
M.bt_off=Vector2.new(0,3);
M.n_off=Vector2.new(0,2);
M.d_off=Vector2.new(0,2);
M.ab_off=Vector2.new(5,0);
M.at_off=Vector2.new(12,0);
M.ao_off=Vector2.new(0,1);
local a={};
m:rH(a,0,Vector3.new(-1,-1,-1),Vector3.new(-1,1,-1),Vector3.new(-1,1,1),Vector3.new(-1,-1,1),Vector3.new(1,-1,-1),Vector3.new(1,1,-1),Vector3.new(1,1,1),Vector3.new(1,-1,1));
M.verts=a;
local B={Head=true,UpperTorso=true,LowerTorso=true,LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true,LeftUpperLeg=true,LeftLowerLeg=true,LeftFoot=true,RightUpperLeg=true,RightLowerLeg=true,RightFoot=true,Torso=true,["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true};
M.body_parts=B;
local N=protect_gui or syn and syn.protect_gui;
local function I(R)if type(N)=="function"then pcall(N,R);
end;
end;
local N=Instance.new("Folder");
I(N);
N.Parent=j.host;
h.own(N);
local R=Instance.new("ScreenGui");
R.ResetOnSpawn=false;
R.IgnoreGuiInset=true;
R.DisplayOrder=100;
I(R);
pcall(function()R.Parent=j.host;
end);
h.own(R);
M.holder=N;
M.av_gui=R;
local h,N={},"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
for I=1,64,1 do
    h[N:sub(I,I)]=I-1;
end;
local function N(I)I=I:gsub("^data:[^,]+,",""):gsub("%s",""):gsub("%-","+"):gsub("_","/");
local R,n={},0;
for E=1,#I,4 do
    local d,w,P,r=h[I:sub(E,E)]or 0,h[I:sub(E+1,E+1)]or 0,I:sub(E+2,E+2),I:sub(E+3,E+3);
    local I,L=h[P]or 0,h[r]or 0;
    E=d*262144+w*4096+I*64+L;
    n+=1;
    R[n]=string.char(t(E/65536)%256);
    if P~="="then n+=1;
    R[n]=string.char(t(E/256)%256);
else
end;
if r~="="then n+=1;
R[n]=string.char(E%256);
else
end;
end;
return table.concat(R);
end;
M.from_base64=N;
local h=D.load("r");
local I;
M.arrow=function()if I~=nil then
    local R=I;
    return R;
end;
if type(h)~="string"then I="";
local R=I;
return R;
elseif  h==""then I="";
local R=I;
return R;
end;
if h:sub(1,13)=="rbxassetid://"then I=h;
local R=I;
return R;
elseif  h:sub(1,8)=="https://"then I=h;
local R=I;
return R;
elseif  h:sub(1,7)=="http://"then I=h;
local R=I;
return R;
end;
if type(writefile)~="function"then I="";
local R=I;
return R;
elseif  type(o)~="function"then I="";
local R=I;
return R;
end;
local R=N(h);
local h="bs_arrow."..(R:sub(1,3)=="\255\216\255"and"jpg"or"png");
if not(pcall(writefile,h,R))then
    I="";
    local N=I;
    return N;
end;
local N,R=pcall(o,h);
I=N and R or"";
R=I;
return R;
end;
local h=j.weak();
local function o(N,I)N.ZIndex=I;
end;
M.set_depth=function(N,I)if h[N]~=I then
    h[N]=I;
    pcall(o,N,I);
end;
end;
M.is_body=function(h)return B[h]==true;
end;
M.is_char_part=function(h)return h:IsA("BasePart")and h.Name~="HumanoidRootPart"and h.Name~="GlowShell";
end;
local function h(o)return o.HasSkinnedMesh;
end;
M.is_deformable=function(o)if o:FindFirstChildWhichIsA("WrapLayer")then
    return true;
end;
if B[o.Name]==true then
    return false;
end;
if o:FindFirstChildWhichIsA("Bone")then
    return true;
end;
local N,I=pcall(h,o);
return N and I==true;
end;
local function h(o,N)o.Archivable=N;
end;
M.safe_clone=function(o)local N=o.Archivable;
if not(N)then
    if not(pcall(h,o,true))then
        return nil;
    end;
end;
local I,R=pcall(o.Clone,o);
if not(N)then
    pcall(h,o,N);
end;
if not(I)then
    return nil;
end;
return R;
end;
M.is_valid_part=function(h)if h then
    if h.Parent then
        if not(h:IsA("BasePart"))then
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
if h.Name=="HumanoidRootPart"then return false;
elseif  h.Name=="GlowShell"then return false;
end;
local o=h.Size;
return o.X~=0 or o.Y~=0 or o.Z~=0;
end;
M.char_parts=function(h,o)local N,I=o or{},0;
if h then
    if h.Parent then
        local R,n=h:GetChildren(),I;
        for h=1,#R,1 do
            o=R[h];
            if B[o.Name]then
                if o:IsA("BasePart")then
                    if M.is_valid_part(o)then
                        h=n+1;
                        N[h]=o;
                        n=h;
                    else
                    end;
                else
                end;
            else
            end;
        end;
        I=n;
    else
    end;
else
end;
for h=#N,I+1,-1 do
    N[h]=nil;
end;
return N,I;
end;
M.bounds=function(h,o)o=o or h and#h or 0;
if o==0 then
    return nil,nil;
end;
local B,N,I,R,n,E,d=1000000000,1000000000,1000000000,-1000000000,-1000000000,-1000000000,0;
for w=1,o,1 do
    local o=h[w];
    if o then
        if o.Parent then
            w=o.Size;
            local h,P,r=w.X,w.Y,w.Z;
            if h~=0 or P~=0 or r~=0 then
                local w,L,Z,X=o.Position,h*0.5,P*0.5,r*0.5;
                local h,o,P,r,q,U=w.X-L,w.X+L,w.Y-Z,w.Y+Z,w.Z-X,w.Z+X;
                B,N,I,R,n,E=if h<B then
                    h
                else
                    B,if P<N then
                        P
                    else
                        N,if q<I then
                            q
                        else
                            I,if o>R then
                                o
                            else
                                R,if r>n then
                                    r
                                else
                                    n,if U>E then
                                        U
                                    else
                                        E;
                                        w=d+1;
                                        d=w;
                                    else
                                    end;
                                else
                                end;
                            else
                            end;
                        end;
                        if d==0 then
                            return nil,nil;
                        end;
                        local h,o,d=(B+R)*0.5,(N+n)*0.5,(I+E)*0.5;
                        return CFrame.new(Vector3.new(h,o,d),Vector3.new(h,o,E)),Vector3.new(R-B,n-N,E-I);
                    end;
                    local h;
                    local function o()return require(K.Controllers.SpectateController);
                end;
                local function K()if h~=nil then
                    local B=h;
                    return B;
                end;
                local B,N=pcall(o);
                h=if B then
                    if type(N)=="table"then if type(N.GetCurrentSpectateInstance)=="function"then N
                else
                    false
                else
                    false
                else
                    false;
                    N=h;
                    return N;
                end;
                local h=b.CurrentCamera;
                local o=h and h.ViewportSize or Vector2.new(1920,1080);
                local B=h and h.CFrame or CFrame.new();
                local N,I,R,n=h and h.FieldOfView or 70,false,0,{vs=o,foc=0};
                M.rt=n;
                local function E(d)return d:getPosition();
            end;
            local function d()local w=b.CurrentCamera;
            if not(w)then
                return;
            end;
            h=w;
            B=w.CFrame;
            N,I=w.FieldOfView,false;
            local b=K();
            if not(b)then
                return;
            end;
            local K,P=pcall(b.GetCurrentSpectateInstance);
            if K then
                if type(P)~="table"then return;
            elseif  P.PerspectiveState~="First-Person"then return;
        end;
    else
        return;
    end;
    b,K=P.CameraPositionSpring,P.CameraRotationSpring;
    if b then
        if not K then
            return;
        end;
    else
        return;
    end;
    local P,r=pcall(E,b);
    if P then
        if typeof(r)~="Vector3"then return;
    end;
else
    return;
end;
P,b=pcall(E,K);
if P then
    if typeof(b)~="Vector3"then return;
elseif  b.Magnitude<1.0E-4 then
    return;
end;
else
    return;
end;
if(w.CFrame.Position-r).Magnitude<=2 then
    return;
end;
B,I=CFrame.lookAt(r,r+b),true;
end;
M.resolve_view=d;
local function b(K,E,w,P,r,L)if not(E)then
    return nil,false,-T;
end;
if L then
    local L=w:PointToObjectSpace(K);
    local Z=-L.Z;
    local X,q,U,z=if Z>-1.0E-4 then
        if Z<1.0E-4 then
            Z<0 and-1.0E-4 or 1.0E-4
        else
            Z
        else
            Z,x(r.X,1),x(r.Y,1),Y(O((P or 70)*0.5));
            local P,J=L.X/(X*z*(q/U)),L.Y/(X*z);
            z,L=q*(0.5+P*0.5),U*(0.5-J*0.5);
            P=Z>0.05 and z>=0 and z<=q and L>=0 and L<=U;
            return Vector2.new(z,L),P,Z;
        end;
        r,w=E:WorldToViewportPoint(K);
        return Vector2.new(r.X,r.Y),w,r.Z;
    end;
    M.project_resolved=b;
    M.project_view=function(K)local E,w,P,r=h,B,N,o;
    return b(K,E,w,P,r,true);
end;
local K,E,w,P,r,L,Z,X,q,U,z,J,y,f,k,g=0,0,0,1,0,0,0,1,0,0,0,1,1,1,1,1;
local function Q()K,E,w,P,r,L,Z,X,q,U,z,J=B:GetComponents();
local c,H,_=x(o.X,1),x(o.Y,1),Y(O((N or 70)*0.5));
y=c*0.5;
f,g=H*0.5,_;
k=_*(c/H);
end;
M.to_screen=function(x)local c,H,_=x.X-K,x.Y-E,x.Z-w;
local K,E,w=c*P+H*Z+_*U,c*r+H*X+_*z,-(c*L+H*q+_*J);
x,H,c=if w>-1.0E-4 then
    if w<1.0E-4 then
        w<0 and-1.0E-4 or 1.0E-4
    else
        w
    else
        w,y,y;
        local P,r,L=H+c*(K/(x*k)),f,f;
        H=r-L*(E/(x*g));
        x=w>0.05 and P>=0 and P<=o.X and H>=0 and H<=o.Y;
        return Vector2.new(P,H),x,w;
    end;
    local K={Camera=nil,CFrame=B,ViewportSize=o,FieldOfView=N,Override=false};
    local function x()d();
    if h then
        o=h.ViewportSize;
    end;
    n.vs=o;
    n.foc=o.Y*0.5/Y(O((N or 70)*0.5));
    Q();
    K.Camera=h;
    K.CFrame=B;
    K.ViewportSize=o;
    K.FieldOfView=N;
    K.Override=I;
end;
local n={};
M.resolver=n;
n.Resolve=function()x();
if not(h)then
    return nil;
end;
return K;
end;
n.Project=function(K,E)local d=E or n.Resolve();
if type(d)~="table"then return nil,false,-T;
end;
return b(K,d.Camera,d.CFrame,d.FieldOfView,d.ViewportSize,d.Override==true);
end;
M.begin_frame=function()R+=1;
x();
local b=R;
return b;
end;
M.frame=function()local b=R;
return b;
end;
M.camera=function()local b=h;
return b;
end;
M.viewport=function()local h=o;
return h;
end;
M.view_frame=function()local h=B;
return h;
end;
M.fov=function()local h=N;
return h;
end;
M.overridden=function()local h=I;
return h;
end;
M.calc_corners=function(h,b,K,T)local x,B,N,I=T or(p(8)),o.X,o.Y,h.Position;
local o,p,n,E,d,w=I.X,I.Y,I.Z,b.X*0.5,b.Y*0.5,b.Z*0.5;
b,I=0,0;
for P=1,8,1 do
    h=a[P];
    T=M.to_screen(Vector3.new(o+E*h.X,p+d*h.Y,n+w*h.Z));
    x[P]=T;
    local p,a=T.X,T.Y;
    B,N,b,I=if p<B then
        p
    else
        B,if a<N then
            a
        else
            N,if p>b then
                p
            else
                b,if a>I then
                    a
                else
                    I;
                end;
                h,o,d,T,n=t(B),t(N),t(b),t(I),K or{};
                n.corners=x;
                n.tl=Vector2.new(h,o);
                n.tr=Vector2.new(d,o);
                n.bl=Vector2.new(h,T);
                n.br=Vector2.new(d,T);
                return n;
            end;
            M.calc_corners_viewport=function(h,b,K,o)local T,x=o.AbsoluteSize,o.AbsolutePosition;
            if T.X<=0 or T.Y<=0 then
                return{corners={},tl=Vector2.zero,tr=Vector2.zero,bl=Vector2.zero,br=Vector2.zero};
            end;
            local p,a=(K.CFrame.Position-h.Position).Magnitude,Y(O((K.FieldOfView or 70)/2));
            h,o=T.Y/(2*p*a),T.X/(2*p*a*(T.X/T.Y));
            local K,Y,O,p,B=b.Y*h*1.15,b.X*o,S:GetGuiInset().Y,x.X+T.X/2,x.Y+T.Y/2;
            b,o,T,a=p-Y/2,B-K/2+O,p+Y/2,B+K/2+O;
            return{corners={Vector2.new(b,o),Vector2.new(T,o),Vector2.new(T,a),Vector2.new(b,a),Vector2.new(b,o),Vector2.new(T,o),Vector2.new(T,a),Vector2.new(b,a)},tl=Vector2.new(t(b),t(o)),tr=Vector2.new(t(T),t(o)),bl=Vector2.new(t(b),t(a)),br=Vector2.new(t(T),t(a))};
        end;
        M.rotate=function(h,b)local K,S,o,t=h.X,h.Y,i(b),G(b);
        return Vector2.new(K*o-S*t,K*t+S*o);
    end;
    local h=j.weak();
    M.parse_col=function(j,b,K)local S=b=="Team Color"or j.itf.shSet.useTeam and not K;
    if S then
        K=j.plr;
        local S=h[K];
        if S then
            if S.frame==R then
                return S.col;
            end;
        end;
        local o=j.itf.getTC(K)or A;
        if S then
            S.frame=R;
            S.col=o;
        else
            h[K]={frame=R,col=o};
        end;
        return o;
    end;
    return b;
end;
return M;
end;
D.t=function()local j=D.load("b");
local h,b=D.load("a"),j.guiservice;
local K=math.min;
local S=math.max;
local o,t,G=Vector2.new,{Line={"From","To"},Square={"Position","Size"},Image={"Position","Size"},Text={"Position"},Circle={"Position"},Triangle={"PointA","PointB","PointC"}},{};
for i,Y in t,nil,nil do
    local O={Visible=true};
    for T=1,#Y,1 do
        O[Y[T]]=true;
    end;
    G[i]=O;
end;
local i,Y,O,T,x,p,A,M,a={},0,0,{},0,{},0,{},{};
local function B(N,I,R,n,E)local d=Y;
for w=1,d,1 do
    local d=i[w];
    if N<d[3]+E then
        if R>d[1]-E then
            if I<d[4]+E then
                if n>d[2]-E then
                    return true;
                end;
            end;
        end;
    end;
end;
return false;
end;
local function N()Y=0;
local I=j.drawmask();
if not(I)then
    return;
end;
local j=#I;
if j==0 then
    return;
end;
local R=b:GetGuiInset();
for b=1,j,1 do
    local j=I[b];
    if typeof(j)=="Instance"then if j.Parent then
        if j.Visible then
            local I,n=j.AbsolutePosition,j.AbsoluteSize;
            if n.X>0.5 then
                if n.Y>0.5 then
                    Y+=1;
                    b=i[Y];
                    if b then
                    else
                        b={};
                        i[Y]=b;
                    end;
                    b[1]=I.X+R.X;
                    b[2]=I.Y+R.Y;
                    b[3]=b[1]+n.X;
                    b[4]=b[2]+n.Y;
                end;
            end;
        end;
    end;
end;
end;
end;
local function j(b,I)local R,n,E,d,w=b.X,b.Y,I.X,I.Y,Y;
local P=false;
for r=1,w,1 do
    local w,L,Z,X,q,U=i[r],E-R,d-n,0,1,true;
    if L==0 then
        U=if R<w[1]then
            false
        else
            if R>w[3]then
                false
            else
                U;
            else
                local z,J=(w[1]-R)/L,(w[3]-R)/L;
                if z>J then
                    z,J=J,z;
                else
                end;
                X,q=if z>X then
                    z
                else
                    X,if J<q then
                        J
                    else
                        q;
                    end;
                    if U then
                        if Z==0 then
                            U=if n<w[2]then
                                false
                            else
                                if n>w[4]then
                                    false
                                else
                                    U;
                                else
                                    local z,J=(w[2]-n)/Z,(w[4]-n)/Z;
                                    if z>J then
                                        z,J=J,z;
                                    else
                                    end;
                                    X,q=if z>X then
                                        z
                                    else
                                        X,if J<q then
                                            J
                                        else
                                            q;
                                        end;
                                    else
                                    end;
                                    if U then
                                        if X<=q then
                                            r=(L*L+Z*Z)^0.5;
                                            if X*r<1 then
                                                if(1-q)*r<1 then
                                                    return nil;
                                                end;
                                            end;
                                            if X>=1-q then
                                                local r,U=R+L*X,n+Z*X;
                                                E,d=r,U;
                                            else
                                                local r,X=R+L*q,n+Z*q;
                                                R,n=r,X;
                                            end;
                                            w=true;
                                            P=w;
                                        else
                                        end;
                                    else
                                    end;
                                end;
                                if not(P)then
                                    return b,I;
                                end;
                                return o(R,n),o(E,d);
                            end;
                            local function b(I,R)local n,E=I.X,I.Y;
                            local d,w,P=n+R.X,E+R.Y,Y;
                            local r=false;
                            for L=1,P,1 do
                                local P=i[L];
                                if n<P[3]then
                                    if d>P[1]then
                                        if E<P[4]then
                                            if w>P[2]then
                                                local Z,X,q,U,z=0;
                                                if P[2]>E then
                                                    L=K(w,P[2]);
                                                    local J=(d-n)*(L-E);
                                                    if J>Z then
                                                        Z,X,q,U,z=J,n,E,d,L;
                                                    else
                                                    end;
                                                else
                                                end;
                                                if P[4]<w then
                                                    local L=S(E,P[4]);
                                                    local J=(d-n)*(w-L);
                                                    if J>Z then
                                                        Z,X,q,U,z=J,n,L,d,w;
                                                    else
                                                    end;
                                                else
                                                end;
                                                if P[1]>n then
                                                    local L=K(d,P[1]);
                                                    local J=(L-n)*(w-E);
                                                    if J>Z then
                                                        Z,X,q,U,z=J,n,E,L,w;
                                                    else
                                                    end;
                                                else
                                                end;
                                                if P[3]<d then
                                                    local L=S(n,P[3]);
                                                    local P=(d-L)*(w-E);
                                                    if P>Z then
                                                        Z,n=P,L;
                                                    else
                                                        n,E,d,w=X,q,U,z;
                                                    end;
                                                else
                                                    n,E,d,w=X,q,U,z;
                                                end;
                                                if Z<=1 then
                                                    return nil;
                                                end;
                                                local P=true;
                                                r=P;
                                            else
                                            end;
                                        else
                                        end;
                                    else
                                    end;
                                else
                                end;
                            end;
                            if not(r)then
                                return I,R;
                            end;
                            return o(n,E),o(d-n,w-E);
                        end;
                        local function I(R)local n,E,d=R.d,R.w,R.keys;
                        for w=1,#d,1 do
                            local P=d[w];
                            n[P]=E[P];
                        end;
                        R.hid=false;
                        n.Visible=true;
                    end;
                    local function R(n)local E,d,w=n.d,n.w,n.cls;
                    if not(d.Visible)then
                        E.Visible=false;
                        n.hid=false;
                        return;
                    end;
                    if Y==0 then
                        I(n);
                        return;
                    end;
                    if w=="Line"then local P,r=j(d.From,d.To);
                    if not(P)then
                        E.Visible=false;
                        n.hid=true;
                        return;
                    end;
                    E.From=P;
                    E.To=r;
                    n.hid=false;
                    E.Visible=true;
                    return;
                end;
                if w=="Square"then if E.Filled then
                    local j,P=b(d.Position,d.Size);
                    if not(j)then
                        E.Visible=false;
                        n.hid=true;
                        return;
                    end;
                    E.Position=j;
                    E.Size=P;
                    n.hid=false;
                    E.Visible=true;
                    return;
                end;
            end;
            local j,b,P,r;
            if w=="Text"then local L,Z=d.Position,E.TextBounds;
            j=E.Center and L.X-Z.X*0.5 or L.X;
            b=j+Z.X;
            P,r=L.Y,L.Y+Z.Y;
        else
            if w=="Circle"then local L,Z=d.Position,E.Radius;
            j,P,b,r=L.X-Z,L.Y-Z,L.X+Z,L.Y+Z;
        else
            if w=="Triangle"then local w,L,Z=d.PointA,d.PointB,d.PointC;
            j,b,P=K(w.X,L.X,Z.X),S(w.X,L.X,Z.X),K(w.Y,L.Y,Z.Y);
            r=S(w.Y,L.Y,Z.Y);
        else
            local K,S=d.Position,d.Size;
            j,P,b,r=K.X,K.Y,K.X+S.X,K.Y+S.Y;
        end;
    end;
end;
if B(j,P,b,r,n.hid and 6 or 0)then
    E.Visible=false;
    n.hid=true;
    return;
end;
I(n);
end;
local function j(b)local K=M[b];
if not(K)then
    return;
end;
local S=T[x];
local I=M[S];
T[K.i]=S;
if I then
    I.i=K.i;
end;
T[x]=nil;
x-=1;
if K.mi>0 then
    S=p[A];
    I=M[S];
    p[K.mi]=S;
    if I then
        I.mi=K.mi;
    end;
    p[A]=nil;
    A-=1;
end;
M[b]=nil;
end;
local function b(K)local S=M[K];
if not(S)then
    return;
end;
j(K);
pcall(S.d.Remove,S.d);
end;
local K={__index=function(S,I)local n=M[S];
if not(n)then
    return nil;
end;
if I=="Remove"then return b;
elseif  I=="Destroy"then return b;
end;
if n.tr[I]then
    return n.w[I];
end;
return n.d[I];
end,__newindex=function(b,S,I)local n=M[b];
if not(n)then
    return;
end;
if not(n.tr[S])then
    b=n.u;
    if b[S]~=I then
        b[S]=I;
        n.d[S]=I;
    end;
    return;
end;
b=n.w[S];
if b~=I then
    n.w[S]=I;
    if Y==0 then
        n.d[S]=I;
    elseif  n.mi==0 then
        n.d[S]=I;
    else
        R(n);
    end;
end;
end
};
local function b(S,I)return S[I];
end;
a.new=function(S,I)local n,E,d,w=Drawing.new(S),G[S]or G.Square,t[S]or t.Square,{};
for t in E,nil,nil do
    local G,P=pcall(b,n,t);
    if G then
        w[t]=P;
    end;
end;
if w.Visible==nil then
    w.Visible=false;
end;
for b=1,#d,1 do
    local t=d[b];
    if w[t]==nil then
        w[t]=o();
    end;
end;
local b=setmetatable({},K);
x+=1;
T[x]=b;
local K={d=n,cls=S,tr=E,keys=d,w=w,u={},hid=false,i=x,mi=0};
M[b]=K;
if I then
    A+=1;
    p[A]=b;
    K.mi=A;
end;
return b;
end;
a.mask_step=function()if not(pcall(N))then
    Y=0;
end;
local b=A>0 and(Y>0 or O>0);
if b then
    local b=A;
    for K=b,1,-1 do
        local b=p[K];
        K=M[b];
        if K then
            if not(pcall(R,K))then
                j(b);
            end;
        end;
    end;
end;
O=Y;
end;
a.count=function()local j=x;
return j;
end;
a.mask_active=function()local j=Y;
return j>0;
end;
a.mask_test=function(j,b,K,S)if Y==0 then
    return false;
end;
return B(j,b,K,S,0);
end;
a.purge=function()local j=x;
for b=j,1,-1 do
    local K=T[b];
    if K then
        local S=M[K];
        if S then
            pcall(S.d.Remove,S.d);
            M[K]=nil;
        end;
    end;
    T[b]=nil;
end;
j=A;
for b=j,1,-1 do
    p[b]=nil;
end;
x,A,Y,O=0,0,0,0;
table.clear(M);
table.clear(i);
end;
h.teardown(a.purge);
return a;
end;
D.u=function()local j=D.load("a");
local h=string.byte;
local b=string.char;
local K,S,o,t=string.sub,{},3,3;
local G,i=Drawing and rawget(Drawing,"Fonts");
if type(G)=="table"then if type(rawget(G,"Monospace"))=="number"then o=G.Monospace;
else
end;
for Y,Y in G,nil,nil do
    if type(Y)=="number"and Y>t then
        t=Y;
    else
    end;
end;
i=o;
else
    i=o;
end;
S.numeric=i;
local o,G,Y=i,0.5;
S.face=function()local O=o;
return O;
end;
S.bounds=function(O,T)local x=Y;
if not(x)then
    local p,A=#T*O,G;
    return p*A,O;
end;
local p=0;
for A=1,#T,1 do
    p+=x[h(T,A)];
end;
return p*O,O;
end;
S.advance=function(h)local O=G;
return h*O;
end;
local function h(O)return type(O)=="string"and#O>20000 and K(O,1,4)=="\0\1\0\0";
end;
local function K()if type(isfile)=="function"then if type(readfile)=="function"then local O,T=pcall(isfile,"bs_inter_600.ttf");
if O then
    if T then
        local O,T=pcall(readfile,"bs_inter_600.ttf");
        if O then
            if h(T)then
                return T;
            end;
        end;
    end;
end;
end;
end;
local O,T=pcall(game.HttpGet,game,"https://fonts.gstatic.com/s/inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuGKYMZg.ttf");
if O then
    if not(h(T))then
        return nil;
    end;
else
    return nil;
end;
if type(writefile)=="function"then pcall(writefile,"bs_inter_600.ttf",T);
end;
return T;
end;
local function h()local O=j.shared.font;
if type(O)=="table"then if O.src=="https://fonts.gstatic.com/s/inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuGKYMZg.ttf"then local T,x=pcall(function()return O.item.Font;
end);
if T then
    if x==O.id then
        return x;
    end;
end;
end;
end;
local O=K();
if not O then
    return nil;
end;
local K,T=pcall(Drawing.new,"Font");
if K then
    if not T then
        return nil;
    end;
else
    return nil;
end;
local K,x=pcall(function()T.Data=O;
return T.Font;
end);
if(if K then
    type(x)~="number"else not K)or x<=t then
        pcall(T.Remove,T);
        return nil;
    end;
    j.shared.font={item=T,id=x,src="https://fonts.gstatic.com/s/inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuGKYMZg.ttf"};
    return x;
end;
local function K(t)local O,T=pcall(Drawing.new,"Text");
if O then
    if not T then
        return nil;
    end;
else
    return nil;
end;
local x,p,A={},0,0;
O=pcall(function()T.Visible=false;
T.Center=false;
T.Outline=false;
T.Font=t;
T.Size=64;
for t=32,126,1 do
    T.Text=b(t);
    local b=T.TextBounds;
    local M=typeof(b)=="Vector2"and b.X/64 or 0;
    x[t]=M;
    if t>32 then
        p+=M;
        A+=1;
    end;
end;
end);
pcall(T.Remove,T);
if O then
    if A==0 then
        return nil;
    elseif  x[87]>x[105]then
        if not(x[105]>0)then
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
O=p/A;
for b=0,31,1 do
    x[b]=O;
end;
x[127]=O;
for b=128,191,1 do
    x[b]=0;
end;
for b=192,255,1 do
    x[b]=O;
end;
return x,O;
end;
local function b()local t=Drawing.new("Text");
t.Visible=false;
t.Center=false;
t.Outline=false;
t.Font=i;
t.Size=16;
t.Text="ABCDEFGHIJKLMNOPQRST";
local i=game:GetService("RunService");
i.RenderStepped:Wait();
i.RenderStepped:Wait();
i=t.TextBounds;
if typeof(i)=="Vector2"then if i.X>1 then
    local O=i.X/20/16;
    if O>0.2 then
        if O<2 then
            G=O;
        end;
    end;
end;
end;
pcall(t.Remove,t);
end;
local function t()local i=h();
if i then
    local h,O=K(i);
    if h then
        Y,G,o=h,O,i;
        return;
    end;
end;
b();
end;
j.spawn(t);
return S;
end;
D.v=function()local j=D.load("a");
local h=D.load("t");
local b,K,S=D.load("u"),{},1;
K.scale=function(o)S=o or 1;
end;
K.k=function()local o=S;
return o;
end;
local o=type(DrawingImmediate)=="table"and type(DrawingImmediate.GetPaint)=="function"and type(DrawingImmediate.FilledRectangle)=="function";
K.immediate=o;
if o then
    local o=DrawingImmediate.Line;
    local t=DrawingImmediate.Rectangle;
    local G=DrawingImmediate.FilledRectangle;
    local i=DrawingImmediate.Triangle;
    local Y=DrawingImmediate.FilledTriangle;
    local O=DrawingImmediate.Quad;
    local T=DrawingImmediate.FilledQuad;
    local x=DrawingImmediate.Circle;
    local p=DrawingImmediate.FilledCircle;
    local A=DrawingImmediate.Text;
    local M=DrawingImmediate.OutlinedText;
    K.line=function(a,B,N,I,R)o(a,B,N,I*S,R);
end;
K.rect=function(o,a,B,N,I,R)t(o,a,B,N*S,R or 0,I);
end;
K.filled_rect=function(o,t,a,B,N)G(o,t,a,B*S,N or 0);
end;
K.tri=function(o,t,G,a,B,N)i(o,t,G,a,B*S,N);
end;
K.filled_tri=function(o,t,G,i,a)Y(o,t,G,i,a*S);
end;
K.quad=function(o,t,G,i,Y,a,B)O(o,t,G,i,Y,a*S,B);
end;
K.filled_quad=function(o,t,G,i,Y,O)T(o,t,G,i,Y,O*S);
end;
K.circle=function(o,t,G,i,Y,O)x(o,t,G,i*S,Y or 24,O);
end;
K.filled_circle=function(o,t,G,i,Y)p(o,t,G,i*S,Y or 24);
end;
K.text=function(o,t,G,i,Y,O)A(o,b.face(t),t,G,i*S,Y,O);
end;
K.outlined_text=function(o,t,G,i,Y,O,T,x)M(o,b.face(t),t,G,i*S,Y,O*S,T,x);
end;
local o;
K.run=function(t)if o then
    return;
end;
local G=DrawingImmediate.GetPaint(0);
o=G:Connect(t);
j.adopt(o);
end;
K.pump=function()end;
return K;
end;
local o,t,G,i={Line={},Square={},Triangle={},Circle={},Text={}},{Line=0,Square=0,Triangle=0,Circle=0,Text=0},{Line=0,Square=0,Triangle=0,Circle=0,Text=0},0;
local function Y(O)local T=G[O]+1;
G[O]=T;
local x=o[O];
local p=x[T];
if p then
else
    p=h.new(O,true);
    x[T]=p;
    if T>t[O]then
        t[O]=T;
    end;
end;
i+=1;
p.ZIndex=i;
return p;
end;
K.line=function(h,O,T,x,p)local A=Y("Line");
A.From=h;
A.To=O;
A.Color=T;
A.Transparency=x*S;
A.Thickness=p;
A.Visible=true;
end;
K.rect=function(h,O,T,x,p)local A=Y("Square");
A.Position=h;
A.Size=O;
A.Color=T;
A.Transparency=x*S;
A.Thickness=p;
A.Filled=false;
A.Visible=true;
end;
K.filled_rect=function(h,O,T,x)local p=Y("Square");
p.Position=h;
p.Size=O;
p.Color=T;
p.Transparency=x*S;
p.Thickness=1;
p.Filled=true;
p.Visible=true;
end;
K.tri=function(h,O,T,x,p,A)local M=Y("Triangle");
M.PointA=h;
M.PointB=O;
M.PointC=T;
M.Color=x;
M.Transparency=p*S;
M.Thickness=A;
M.Filled=false;
M.Visible=true;
end;
K.filled_tri=function(h,O,T,x,p)local A=Y("Triangle");
A.PointA=h;
A.PointB=O;
A.PointC=T;
A.Color=x;
A.Transparency=p*S;
A.Filled=true;
A.Visible=true;
end;
K.quad=function(h,O,T,x,p,A,M)K.line(h,O,p,A,M);
K.line(O,T,p,A,M);
K.line(T,x,p,A,M);
K.line(x,h,p,A,M);
end;
K.filled_quad=function(h,O,T,x,p,A)K.filled_tri(h,O,T,p,A);
K.filled_tri(h,T,x,p,A);
end;
K.circle=function(h,O,T,x,p,A)local M=Y("Circle");
M.Position=h;
M.Radius=O;
M.Color=T;
M.Transparency=x*S;
M.NumSides=p or 24;
M.Thickness=A;
M.Filled=false;
M.Visible=true;
end;
K.filled_circle=function(h,O,T,x,p)local A=Y("Circle");
A.Position=h;
A.Radius=O;
A.Color=T;
A.Transparency=x*S;
A.NumSides=p or 24;
A.Filled=true;
A.Visible=true;
end;
K.text=function(h,O,T,x,p,A)local M=Y("Text");
M.Font=b.face(O);
M.Size=O;
M.Text=p;
M.Position=h;
M.Color=T;
M.Transparency=x*S;
M.Center=A;
M.Outline=false;
M.Visible=true;
end;
K.outlined_text=function(h,O,T,x,p,A,M,a)A=Y("Text");
A.Font=b.face(O);
A.Size=O;
A.Text=M;
A.Position=h;
A.Color=T;
A.Transparency=x*S;
A.Center=a;
A.Outline=true;
A.OutlineColor=p;
A.Visible=true;
end;
local function h(b)local Y=o[b];
for O=G[b]+1,t[b],1 do
    local T=Y[O];
    if T then
        T.Visible=false;
    end;
end;
G[b]=0;
end;
local function b()h("Line");
h("Square");
h("Triangle");
h("Circle");
h("Text");
i=0;
end;
local h;
K.run=function(Y)h=Y;
end;
K.pump=function()if not(h)then
    return;
end;
pcall(h);
b();
end;
j.teardown(function()for j,h in o,nil,nil do
    for b=t[j],1,-1 do
        h[b]=nil;
    end;
    t[j]=0;
    G[j]=0;
end;
i,S=0,1;
end);
return K;
end;
D.w=function()local j,h=D.load("a"),D.load("s");
local b,K,S,o,t=h.av_gui,{},{},0,0;
local function G()local i=Instance.new("ImageLabel");
i.AnchorPoint=Vector2.new(0.5,0.5);
i.BackgroundTransparency=1;
i.BorderSizePixel=0;
i.ScaleType=Enum.ScaleType.Fit;
i.Image=h.arrow();
i.Visible=false;
i.ZIndex=40;
i.Parent=b;
return{image=i,shown=false};
end;
local h,i,Y={},0,0;
K.open=function()t,Y=0,0;
end;
local function O()local T=Instance.new("ImageLabel");
T.AnchorPoint=Vector2.new(0.5,0.5);
T.BackgroundTransparency=1;
T.BorderSizePixel=0;
T.ScaleType=Enum.ScaleType.Fit;
T.Visible=false;
T.ZIndex=42;
T.Parent=b;
return{image=T,shown=false};
end;
K.icon=function(T,x,p,A,M,a)Y+=1;
local B=h[Y];
if B then
else
    B=O();
    i+=1;
    h[i]=B;
end;
local O=B.image;
if B.asset~=A then
    B.asset=A;
    O.Image=A;
end;
if B.x~=T or B.y~=x then
    B.x=T;
    B.y=x;
    O.Position=UDim2.fromOffset(T,x);
end;
if B.size~=p then
    B.size=p;
    O.Size=UDim2.fromOffset(p,p);
end;
if B.col~=M then
    B.col=M;
    O.ImageColor3=M;
end;
T=1-(a or 1);
if B.alpha~=T then
    B.alpha=T;
    O.ImageTransparency=T;
end;
if not(B.shown)then
    B.shown=true;
    O.Visible=true;
end;
end;
K.put=function(O,T,x,p,A,M)t+=1;
local a=S[t];
if a then
else
    a=G();
    o+=1;
    S[o]=a;
end;
local G=a.image;
if a.x~=O or a.y~=T then
    a.x=O;
    a.y=T;
    G.Position=UDim2.fromOffset(O,T);
end;
if a.size~=x then
    a.size=x;
    G.Size=UDim2.fromOffset(x,x);
end;
if a.rotation~=p then
    a.rotation=p;
    G.Rotation=p;
end;
if a.col~=A then
    a.col=A;
    G.ImageColor3=A;
end;
O=1-(M or 1);
if a.alpha~=O then
    a.alpha=O;
    G.ImageTransparency=O;
end;
if not(a.shown)then
    a.shown=true;
    G.Visible=true;
end;
end;
local G,O,T={},0,0;
local function x()local p=Instance.new("ImageLabel");
p.AnchorPoint=Vector2.new(0.5,0.5);
p.BackgroundTransparency=1;
p.BorderSizePixel=0;
p.ScaleType=Enum.ScaleType.Fit;
p.Visible=false;
p.ZIndex=41;
p.Parent=b;
return{image=p,shown=false};
end;
K.avatar=function(b,p,A,M)T+=1;
local a=G[T];
if a then
else
    a=x();
    O+=1;
    G[O]=a;
end;
local x=a.image;
if a.uid~=M then
    a.uid=M;
    x.Image="rbxthumb://type=AvatarHeadShot&id="..tostring(M).."&w=48&h=48";
end;
if a.x~=b or a.y~=p then
    a.x=b;
    a.y=p;
    x.Position=UDim2.fromOffset(b,p);
end;
if a.size~=A then
    a.size=A;
    x.Size=UDim2.fromOffset(A,A);
end;
if not(a.shown)then
    a.shown=true;
    x.Visible=true;
end;
end;
K.close=function()local b,x=t+1,o;
for p=b,x,1 do
    local A=S[p];
    if A then
        if A.shown then
            A.shown=false;
            A.image.Visible=false;
        end;
    end;
end;
x,b=T+1,O;
for p=x,b,1 do
    local A=G[p];
    if A then
        if A.shown then
            A.shown=false;
            A.image.Visible=false;
        end;
    end;
end;
x,b=Y+1,i;
for p=x,b,1 do
    local b=h[p];
    if b then
        if b.shown then
            b.shown=false;
            b.image.Visible=false;
        end;
    end;
end;
T=0;
end;
K.purge=function()local b=o;
for x=b,1,-1 do
    local p=S[x];
    S[x]=nil;
    if p then
        pcall(p.image.Destroy,p.image);
    end;
end;
b=O;
for S=b,1,-1 do
    local x=G[S];
    G[S]=nil;
    if x then
        pcall(x.image.Destroy,x.image);
    end;
end;
b=i;
for S=b,1,-1 do
    local b=h[S];
    h[S]=nil;
    if b then
        pcall(b.image.Destroy,b.image);
    end;
end;
o,t,O,T,i,Y=0,0,0,0,0,0;
end;
j.teardown(K.purge);
return K;
end;
D.x=function()local j,h=D.load("b"),D.load("s");
local b=j.lp;
local K=table.find;
local S=os.clock;
local o=Color3.new().Lerp;
local t,G=math.sin,{};
local i=j.weak();
local Y=j.weak();
G.char_info=function(O)local T=Y[O];
if T then
else
    T={};
    Y[O]=T;
end;
return T;
end;
G.shared_for=function(Y,O)local T=i[O];
if T then
else
    T={};
    i[O]=T;
end;
local i=h.frame();
if T.frame~=i then
    T.frame=i;
    T.vis=false;
    local i=Y.isFr(O);
    T.fr=i;
    local x=Y.tSet[i and"fr"or"en"];
    T.opt=x;
    T.clone=Y._clones[O];
    i=x.en;
    if(if i then
        O==b and not Y.allowlocal
    else
        not i)or O.UserId~=nil and#Y.wlist>0 and not K(Y.wlist,O.UserId)then
            T.en=false;
            T.char=nil;
        else
            x=Y.getChar(O);
            T.char=x;
            T.en=x~=nil;
        end;
    end;
    return T;
end;
local b=j.weak();
G.opt_flags=function(j,K)j=b[K];
if j then
else
    j={};
    b[K]=j;
end;
local b=h.frame();
if j.frame~=b then
    j.frame=b;
    local b,i,Y=(K.hb or K.ht)and true or false,(K.ab or K.at)and true or false,(K.bomb or K.scope or K.flashed or K.defuse)and true or false;
    j.hp=b;
    j.arm=i;
    j.wep=(K.wep or K.wepIcon)and true or false;
    j.mon=K.mon and true or false;
    j.pn=K.pn and true or false;
    j.ind=Y;
    j.corn=(b or i or Y or K.box or K.name or K.av or K.dis or K.wep or K.wepIcon or K.mon or K.pn or K.tr or K.b3d)and true or false;
end;
return j;
end;
G.grad=function(j,b,K,i)return o(j,b,t(K*3.1416+S()*2+(i or 0)*6.283)*0.5+0.5);
end;
G.box_col=function(j,b,K,S,t,i)return j and o(b,K,(S-t)/i)or b;
end;
G.find_part=function(j,b)local K=j:FindFirstChild(b);
if K then
    if K.Parent==j then
        if K:IsA("BasePart")then
            return K;
        end;
    end;
end;
return nil;
end;
G.draw_line=function(j,b,K,S,o,t)if o then
    if t then
        local i,Y=K(o);
        local o,O=K(t);
        if Y then
            if O then
                S.From=i;
                S.To=o;
                S.Visible=true;
                S.Color=h.parse_col(j,b.skelCol[1]);
                S.Transparency=b.skelCol[2];
                return true;
            end;
        end;
    end;
end;
S.Visible=false;
return false;
end;
return G;
end;
D.y=function()local j,h,b=D.load("b"),{},{};
local K=j.storage:FindFirstChild("Database");
j=K and(K:FindFirstChild("Custom"));
K=j and(j:FindFirstChild("Weapons"));
if K then
    j=K:GetChildren();
    for K=1,#j,1 do
        local S=j[K];
        if S:IsA("ModuleScript")then
            local j,o=pcall(require,S);
            if j then
                if type(o)=="table"then K=o.Icon;
                if type(K)=="string"then if K~=""then h[S.Name]=K;
            end;
        end;
    end;
end;
end;
end;
end;
b.map=h;
b.of=function(j)if type(j)~="string"then return nil;
elseif  j==""then return nil;
end;
return h[j];
end;
return b;
end;
D.z=function()local j=D.load("s");
local h=D.load("x");
local b=D.load("v");
local K=D.load("u");
local S=D.load("w");
local o=D.load("y");
local t=math.floor;
local G=math.round;
local i=math.min;
local Y=math.clamp;
local O=Color3.new().Lerp;
local T=Vector2.zero.Lerp;
local x=string.sub;
local p=Vector2.new;
local A=j.hb_off;
local M=j.ht_off;
local a=j.ho_off;
local B=j.bb_off;
local N=j.bo_off;
local I=j.bt_off;
local R=j.n_off;
local n,E,d=Color3.new(),{bx=0,by=0,lx=0,ly=0,rx=0,ry=0,sb=0,sl=0,sr=0},{bone=function(w,P,r,L,Z)if L then
    if not(Z)then
        return;
    end;
else
    return;
end;
local X,q=w:project(L);
local L,U=w:project(Z);
if q then
    if U then
        b.line(X,L,P,r,1);
    end;
end;
end
};
local function w(P,r,L)L=L or 0;
if r=="right"then local Z=L*7;
local X=p(A.X+Z,0);
return P.tr+X,P.br+X,a,p(M.X+Z,0),"v";
elseif  r=="bottom"then local Z=L*22;
local X=p(0,B.Y+Z);
return P.bl+X,P.br+X,N,p(0,I.Y+Z),"h";
end;
r=L*7;
local N=p(A.X+r,0);
return P.tl-N,P.bl-N,a,p(M.X+r,0),"v";
end;
d.bar_geom=w;
local function a(N,I,P,r,L,Z)for X=1,10,1 do
    local q,U=(X-1)/10,X/10;
    b.line(T(N,I,q),T(N,I,U),O(P,r,(q+U)*0.5),L,Z);
end;
end;
local function N(I,P,r,L,Z,X,q,U,z)local J=#I;
if J==0 then
    return 0;
end;
local y=K.bounds(L,I);
local f=P-y*0.5;
for k=1,J,1 do
    local g,Q=x(I,k,k),J>1 and(k-1)/(J-1)or 0;
    P=h.grad(q,U,Q,z);
    if Z then
        b.outlined_text(p(f,r),L,P,X,Z,X,g,false);
    else
        b.text(p(f,r),L,P,X,g,false);
    end;
    f+=K.bounds(L,g);
end;
return y;
end;
d.grad_text=N;
d.place=function(x,I,P,r,L,Z,X,q,U,z)local J,y=K.bounds(r,I);
local f,k;
if P=="left"then f,k=E.lx-J*0.5,E.ly+E.sl+y*0.5;
E.sl=E.sl+(y+2);
else
    if P=="right"then f,k=E.rx+J*0.5,E.ry+E.sr+y*0.5;
    E.sr=E.sr+(y+2);
else
    f,k=E.bx,E.by+E.sb+y*0.5;
    E.sb=E.sb+(y+2);
end;
end;
if q then
    N(I,f,k-y*0.5,r,X,Z,U,z,x.ph);
elseif  X then
    b.outlined_text(p(f,k),r,L,Z,X,Z,I,true);
else
    b.text(p(f,k),r,L,Z,I,true);
end;
end;
d.place_icon=function(x,x,I,P,r,L)local Z,X;
if I=="left"then Z,X=E.lx-P*0.5,E.ly+E.sl+P*0.5;
E.sl=E.sl+(P+2);
else
    if I=="right"then Z,X=E.rx+P*0.5,E.ry+E.sr+P*0.5;
    E.sr=E.sr+(P+2);
else
    Z,X=E.bx,E.by+E.sb+P*0.5;
    E.sb=E.sb+(P+2);
end;
end;
S.icon(t(Z),t(X),P,x,r,(L or 1)*b.k());
end;
local function x(I,P,r,L,Z,X,q,U,z)local J,y=P.tl,P.br;
local f,k,g,Q=J.X,J.Y,y.X-1,y.Y-1;
I,J=g-f+1,Q-k+1;
if I<=0 then
    return;
elseif  J<=0 then
    return;
end;
P,y=t(I*0.25),t(J*0.25);
P,y=if P<1 then
    1
else
    P,if y<1 then
        1
    else
        y;
        I=Q-k;
        I=if I<=0 then
            1
        else
            I;
            if U then
                b.filled_rect(p(f-1,k-1),p(P+2,3),q,z);
                b.filled_rect(p(g-P,k-1),p(P+2,3),q,z);
                b.filled_rect(p(f-1,Q-1),p(P+2,3),q,z);
                b.filled_rect(p(g-P,Q-1),p(P+2,3),q,z);
                b.filled_rect(p(f-1,k-1),p(3,y+2),q,z);
                b.filled_rect(p(g-1,k-1),p(3,y+2),q,z);
                b.filled_rect(p(f-1,Q-y),p(3,y+2),q,z);
                b.filled_rect(p(g-1,Q-y),p(3,y+2),q,z);
            end;
            z,J=h.box_col(Z,r,L,k,k,I),h.box_col(Z,r,L,Q,k,I);
            b.filled_rect(p(f,k),p(P,1),z,X);
            b.filled_rect(p(g-P+1,k),p(P,1),z,X);
            b.filled_rect(p(f,Q),p(P,1),J,X);
            b.filled_rect(p(g-P+1,Q),p(P,1),J,X);
            P=Z and i(6,y)or 1;
            for c=1,P,1 do
                U,J=t(y*(c-1)/P),t(y*c/P);
                J=if J<=U then
                    U+1
                else
                    J;
                    local P,y,c,H=k+U,k+J,Q-J+1,Q-U+1;
                    z,q=h.box_col(Z,r,L,(P+y)*0.5,k,I),h.box_col(Z,r,L,(c+H)*0.5,k,I);
                    b.filled_rect(p(f,P),p(1,y-P),z,X);
                    b.filled_rect(p(g,P),p(1,y-P),z,X);
                    b.filled_rect(p(f,c),p(1,H-c),q,X);
                    b.filled_rect(p(g,c),p(1,H-c),q,X);
                end;
            end;
            local function h(I,P,r,L,Z)local X,q=P.tl,P.br;
            local U,z,J,y=X.X,X.Y,q.X-1,q.Y-1;
            P,X=J-U+1,y-z+1;
            if P<=0 then
                return;
            elseif  X<=0 then
                return;
            end;
            b.filled_rect(p(U,z),p(P,1),r,Z);
            b.filled_rect(p(U,y),p(P,1),L,Z);
            q=i(24,X);
            for y=1,q,1 do
                I,P=t(X*(y-1)/q),t(X*y/q);
                P=if P<=I then
                    I+1
                else
                    P;
                    local q,y,f=z+I,z+P,O(r,L,(I+P)*0.5/X);
                    b.filled_rect(p(U,q),p(1,y-q),f,Z);
                    b.filled_rect(p(J,q),p(1,y-q),f,Z);
                end;
            end;
            local function I(P,r,L,Z,X)local q=r.Y;
            if q<=0 then
                return;
            elseif  r.X<=0 then
                return;
            end;
            local U,z,J=i(24,q),P.tl.X,P.tl.Y;
            for y=1,U,1 do
                local f,k=t(q*(y-1)/U),t(q*y/U);
                k=if k<=f then
                    f+1
                else
                    k;
                    P=O(L,Z,(f+k)*0.5/q);
                    b.filled_rect(p(z,J+f),p(r.X,k-f),P,X);
                end;
            end;
            d.draw=function(P)if not(P.en)then
                return;
            end;
            if P._quiet then
                return;
            end;
            local r,L,Z,X=P.itf,P.opt,P.corn,P.onSc or false;
            local q,U=r.shSet.tSz,r._clones[P.plr];
            if not(X)then
                if L.offAr then
                    if P.dir then
                        if not(U)then
                            local z,J=j.viewport(),L.offArPad or 18;
                            local y,f=z*0.5,P.dir;
                            local z,k,g=y+f*i((y.X-J)/math.max(math.abs(f.X),1.0E-4),(y.Y-J)/math.max(math.abs(f.Y),1.0E-4)),L.offArCol,math.deg(math.atan2(f.Y,f.X))+90;
                            S.put(t(z.X),t(z.Y),L.offArSz or 22,g,k[1],(k[2]or 1)*b.k());
                        end;
                    end;
                end;
                return;
            end;
            if not(Z)then
                return;
            end;
            local i,z,J,y,f=Z.br-Z.tl,L.box,L.boxType=="Corners",L.boxGrd,j.parse_col(P,L.boxOCol[1],true);
            if z then
                if L.boxF then
                    if L.boxFGrd then
                        I(Z,i,L.boxFGrdCol[1],L.boxFGrdCol[2],L.boxFCol[2]);
                    else
                        b.filled_rect(Z.tl,i,j.parse_col(P,L.boxFCol[1]),L.boxFCol[2]);
                    end;
                end;
            end;
            if z then
                if J then
                    x(P,Z,y and L.boxGrdCol[1]or j.parse_col(P,L.boxCol[1]),L.boxGrdCol[2],y,L.boxCol[2],f,L.boxO,L.boxOCol[2]);
                elseif  y then
                    if L.boxO then
                        b.rect(Z.tl,i,f,L.boxOCol[2],3);
                    end;
                    h(P,Z,L.boxGrdCol[1],L.boxGrdCol[2],L.boxCol[2]);
                else
                    if L.boxO then
                        b.rect(Z.tl,i,f,L.boxOCol[2],3);
                    end;
                    b.rect(Z.tl,i,j.parse_col(P,L.boxCol[1]),L.boxCol[2],1);
                end;
            end;
            r,f,X,U,y=L.hbSide or"left",L.abSide or"right",L.hb,L.ab,0;
            local h,x,I,k,g=if X then
                if U then
                    if r==f then
                        1
                    else
                        0
                    else
                        0
                    else
                        0,0,0,0,0;
                        if X then
                            local Q,c,H,_,s=w(Z,r,y);
                            i=P.maxHp>0 and P.hp/P.maxHp or 0;
                            J=T(c,Q,i);
                            if L.hbo then
                                b.line(Q-H,c+H,j.parse_col(P,L.hboCol[1],true),L.hboCol[2],3);
                            end;
                            if L.hbGrd then
                                a(J,c,L.hbGrdCol[1],L.hbGrdCol[2],1,1);
                            elseif  L.hbCol and L.hbCol[1]then
                                b.line(J,c,j.parse_col(P,L.hbCol[1]),L.hbCol[2]or 1,1);
                            else
                                b.line(J,c,O(L.dyCol,L.hlCol,i),1,1);
                            end;
                            if L.ht then
                                z=G(P.hp).."hp";
                                local O,F=K.bounds(q,z);
                                H=T(c,Q,i);
                                local Q,c;
                                if s=="h"then Q,c=H.X-O*0.5,H.Y+_.Y;
                            else
                                if r=="right"then Q,c=H.X+_.X,H.Y-F*0.5;
                            else
                                Q,c=H.X-_.X-O,H.Y-F*0.5;
                            end;
                        end;
                        local H=L.htOut and j.parse_col(P,L.htOCol,true)or nil;
                        if L.htGrd then
                            N(z,Q+O*0.5,c,q,H,L.htCol[2],L.htGrdCol[1],L.htGrdCol[2],P.ph);
                        elseif  H then
                            b.outlined_text(p(Q,c),q,j.parse_col(P,L.htCol[1]),L.htCol[2],H,L.htCol[2],z,false);
                        else
                            b.text(p(Q,c),q,j.parse_col(P,L.htCol[1]),L.htCol[2],z,false);
                        end;
                        x,I=O,F;
                    else
                    end;
                else
                end;
                if U then
                    local O,Q,c,H,_=w(Z,f,h);
                    y=L.armMax or 100;
                    J=Y(P.arm/y,0,1);
                    z=T(Q,O,J);
                    if L.abo then
                        b.line(O-c,Q+c,j.parse_col(P,L.aboCol[1],true),L.aboCol[2],3);
                    end;
                    if L.abGrd then
                        a(z,Q,L.abGrdCol[1],L.abGrdCol[2],1,1);
                    else
                        b.line(z,Q,j.parse_col(P,L.abCol[1]),L.abCol[2]or 1,1);
                    end;
                    if L.at then
                        c=G(P.arm).."ap";
                        local Y,a=K.bounds(q,c);
                        i=T(Q,O,J);
                        local O,T;
                        if _=="h"then O,T=i.X-Y*0.5,i.Y+H.Y;
                    else
                        if f=="left"then O,T=i.X-H.X-Y,i.Y-a*0.5;
                    else
                        O,T=i.X+H.X,i.Y-a*0.5;
                    end;
                end;
                local w=L.atOut and j.parse_col(P,L.atOCol,true)or nil;
                if w then
                    b.outlined_text(p(O,T),q,j.parse_col(P,L.atCol[1]),L.atCol[2],w,L.atCol[2],c,false);
                else
                    b.text(p(O,T),q,j.parse_col(P,L.atCol[1]),L.atCol[2],c,false);
                end;
                k,g=Y,a;
            else
            end;
        else
        end;
        J,y=0,0;
        if L.name then
            z=P.plr.DisplayName;
            local Y,O=K.bounds(q,z);
            local K,T,a=(Z.tl.X+Z.tr.X)*0.5,(Z.tl.Y+Z.tr.Y)*0.5-O-R.Y,L.nOut and j.parse_col(P,L.nOCol,true)or nil;
            if L.nGrd then
                N(z,K,T,q,a,L.nCol[2],L.nGrdCol[1],L.nGrdCol[2],P.ph);
            elseif  a then
                b.outlined_text(p(K,T),q,j.parse_col(P,L.nCol[1]),L.nCol[2],a,L.nCol[2],z,true);
            else
                b.text(p(K,T),q,j.parse_col(P,L.nCol[1]),L.nCol[2],z,true);
            end;
            J,y=Y,O;
        else
        end;
        if L.av then
            local b,K,Y,O,T=q+6,(Z.tl.X+Z.tr.X)*0.5,(Z.tl.Y+Z.tr.Y)*0.5;
            if L.name and J>0 then
                O,T=K+J*0.5+b*0.5+4,Y-y*0.5-R.Y;
            else
                O,T=K,Y-b*0.5-R.Y;
            end;
            Y=P.plr;
            S.avatar(t(O),t(T),b,type(Y)=="table"and Y.avatar or Y.UserId);
        end;
        i,y,z=6,6,0;
        if X then
            if r=="left"then i+=A.X+3+0;
            i=if L.ht then
                i+(M.X+math.max(x,24))
            else
                i;
            else
                if r=="right"then y+=A.X+3+0;
                y=if L.ht then
                    y+(M.X+math.max(x,24))
                else
                    y;
                else
                    J=B.Y+4+0;
                    J=if L.ht then
                        J+I
                    else
                        J;
                        z=if J>z then
                            J
                        else
                            z;
                        end;
                    end;
                else
                end;
                if U then
                    if f=="left"then i+=A.X+3+h*7;
                    i=if L.at then
                        i+(M.X+math.max(k,24))
                    else
                        i;
                    else
                        if f=="right"then y+=A.X+3+h*7;
                        y=if L.at then
                            y+(M.X+math.max(k,24))
                        else
                            y;
                        else
                            J=B.Y+4+h*22;
                            J=if L.at then
                                J+g
                            else
                                J;
                                z=if J>z then
                                    J
                                else
                                    z;
                                end;
                            end;
                        else
                        end;
                        E.bx=(Z.bl.X+Z.br.X)*0.5;
                        E.by=(Z.bl.Y+Z.br.Y)*0.5+j.d_off.Y+z;
                        E.lx=Z.tl.X-i;
                        E.rx=Z.tr.X+y;
                        E.ly=Z.tl.Y;
                        E.ry=Z.tr.Y;
                        E.sb=0;
                        E.sl=0;
                        E.sr=0;
                        U,f,X=P.indicators,P.fr or false,d.place;
                        if U then
                            if L.bomb then
                                if not f then
                                    if U.bomb==true then
                                        X(P,"bomb",L.bombPos or"right",q,j.parse_col(P,L.bombCol[1]),L.bombCol[2],n,L.bombGrd,L.bombGrdCol[1],L.bombGrdCol[2]);
                                    end;
                                end;
                            end;
                            if L.scope then
                                if not f then
                                    if U.scope==true then
                                        X(P,"scope",L.scopePos or"right",q,j.parse_col(P,L.scopeCol[1]),L.scopeCol[2],n,L.scopeGrd,L.scopeGrdCol[1],L.scopeGrdCol[2]);
                                    end;
                                end;
                            end;
                            if L.flashed then
                                if U.flashed==true then
                                    X(P,"flashed",L.flashedPos or"right",q,j.parse_col(P,L.flashedCol[1]),L.flashedCol[2],n,L.flashedGrd,L.flashedGrdCol[1],L.flashedGrdCol[2]);
                                end;
                            end;
                            if L.defuse then
                                if not f then
                                    if U.defuse==true then
                                        X(P,"defuse",L.defusePos or"right",q,j.parse_col(P,L.defuseCol[1]),L.defuseCol[2],n,L.defuseGrd,L.defuseGrdCol[1],L.defuseGrdCol[2]);
                                    end;
                                end;
                            end;
                        end;
                        if L.dis then
                            X(P,G(P.dis).." studs",L.dPos or"bottom",q,j.parse_col(P,L.dCol[1]),L.dCol[2],L.dOut and j.parse_col(P,L.dOCol,true)or nil,L.dGrd,L.dGrdCol[1],L.dGrdCol[2]);
                        end;
                        if L.wep then
                            Z=P.wep;
                            if type(Z)=="string"then if Z~=""then X(P,Z,L.wPos or"bottom",q,j.parse_col(P,L.wCol[1]),L.wCol[2],L.wOut and j.parse_col(P,L.wOCol,true)or nil,L.wGrd,L.wGrdCol[1],L.wGrdCol[2]);
                        end;
                    end;
                end;
                if L.wepIcon then
                    J=o.of(P.wep);
                    if J then
                        U=L.wepIconCol;
                        d.place_icon(P,J,L.wepIconPos or"bottom",L.wepIconSz or 16,j.parse_col(P,U[1]),U[2]);
                    end;
                end;
                if L.mon then
                    X(P,"$"..t(P.mon),L.monPos or"right",q,j.parse_col(P,L.monCol[1]),L.monCol[2],n,L.monGrd,L.monGrdCol[1],L.monGrdCol[2]);
                end;
                if L.pn then
                    X(P,t(P.pn).."ms",L.pnPos or"right",q,j.parse_col(P,L.pnCol[1]),L.pnCol[2],n,L.pnGrd,L.pnGrdCol[1],L.pnGrdCol[2]);
                end;
                if L.skel then
                    if P.skpts then
                        q,f,J,X=P.skpts,j.parse_col(P,L.skelCol[1]),L.skelCol[2],d.bone;
                        X(P,f,J,q.hd,q.ur);
                        X(P,f,J,q.ur,q.lr);
                        X(P,f,J,q.ur,q.lua);
                        X(P,f,J,q.lua,q.lfa);
                        X(P,f,J,q.ur,q.rua);
                        X(P,f,J,q.rua,q.rfa);
                        X(P,f,J,q.lr,q.lul);
                        X(P,f,J,q.lul,q.lll);
                        X(P,f,J,q.lr,q.rul);
                        X(P,f,J,q.rul,q.rll);
                    end;
                end;
            end;
            return d;
        end;
        D.A=function()local j,h=D.load("b"),D.load("s");
        local b=D.load("x");
        local K=j.guiservice;
        local j=getgenv();
        local S=math.tan;
        local o=math.rad;
        local t=math.min;
        local G=table.clear;
        local i=CFrame.fromMatrix;
        local Y,O=CFrame.identity.PointToObjectSpace,{};
        O.__index=O;
        O.new=function(T,x)return setmetatable({plr=T,itf=x,ph=math.random(),char=nil,en=false,fr=false,onSc=false,dis=0,corn=nil,charCache={},cacheValid=false,links={},skpts=nil,dir=nil,viewport=nil,activeCam=nil,indicators=nil,hp=0,maxHp=100,arm=0,wep="",mon=0,pn=0,_hd=nil,_quiet=false,_cornT={},_cornPts={},_arSnap=true},O);
    end;
    O.project=function(T,x)local p,A=T.viewport,T.activeCam;
    if p then
        T=p.AbsoluteSize;
        if T.X<1 then
            return Vector2.zero,false,0;
        elseif  T.Y<1 then
            return Vector2.zero,false,0;
        end;
        local M=A.CFrame:PointToObjectSpace(x);
        if M.Z>-0.05 then
            return Vector2.zero,false,0;
        end;
        local a,B=S(o((A.FieldOfView or 70)*0.5)),-M.Z;
        local S,o,N=M.X/(B*a*(T.X/T.Y)),M.Y/(B*a),p.AbsolutePosition+K:GetGuiInset();
        return Vector2.new(N.X+T.X*(0.5+S*0.5),N.Y+T.Y*(0.5-o*0.5)),true,B;
    end;
    if h.overridden()then
        return h.project_view(x);
    end;
    local K,S=A:WorldToViewportPoint(x);
    return Vector2.new(K.X,K.Y),S,K.Z;
end;
O.drop_events=function(K)local S=K.links;
local K,o=S.added,S.removed;
if K then
    pcall(K.Disconnect,K);
    S.added=nil;
end;
if o then
    pcall(o.Disconnect,o);
    S.removed=nil;
end;
end;
local function K(S,o)if h.body_parts[o.Name]then
    S.cacheValid=false;
end;
end;
O.watch=function(S,o)S:drop_events();
if not(o)then
    return;
end;
local T=S.links;
T.added=o.ChildAdded:Connect(function(x)K(S,x);
end);
T.removed=o.ChildRemoved:Connect(function(o)K(S,o);
end);
end;
O.validate=function(K)local S=K.char;
if S then
    if S.Parent then
        if K.cacheValid==false then
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
local o=K.charCache;
K=#o;
if K==0 then
    return false;
end;
for T=1,t(3,K),1 do
    local K=o[T];
    if K then
        if K.Parent then
            if K.Parent~=S then
                return false;
            end;
        else
            return false;
        end;
    else
        return false;
    end;
end;
return true;
end;
O.rebuild=function(K)local S=K.charCache;
if K.char then
    if not(K.char.Parent)then
        G(S);
        return;
    end;
else
    G(S);
    return;
end;
h.char_parts(K.char,S);
K.cacheValid=true;
end;
O.update=function(K)local S=K.itf;
local o=b.shared_for(S,K.plr);
local t=o.opt;
K.opt=t;
K.indicators=nil;
K._quiet=false;
local T=K.plr;
if if T then
    not K.plr.Parent
else
    not T then
        K.en=false;
        K.char=nil;
        K.onSc=false;
        G(K.charCache);
        K.cacheValid=false;
        K.skpts=nil;
        K._hd=nil;
        K:drop_events();
        return;
    end;
    T=o.char;
    if T~=K.char then
        K.char=T;
        G(K.charCache);
        K.cacheValid=false;
        K.cacheChar=nil;
        K.skpts=nil;
        K.dir=nil;
        K._hd=nil;
        K._arSnap=true;
        K:watch(T);
    end;
    K.en=o.en;
    K.fr=o.fr;
    if not(K.en)then
        K.onSc=false;
        K.cacheValid=false;
        K.skpts=nil;
        return;
    end;
    T=K._hd;
    if if T then
        T.Parent~=K.char
    else
        not T then
            T=K.char and K.char:FindFirstChild("Head")or nil;
            K._hd=T;
        else
        end;
        if if T then
            not T.Parent
        else
            not T then
                G(K.charCache);
                K.cacheValid=false;
                K.skpts=nil;
                K.onSc=false;
                return;
            end;
            local x,p=h.camera(),o.clone;
            local A=p and p.viewport;
            if A then
                if not(rawget(j,"VISUALS_TAB_OPEN"))then
                    K.onSc=false;
                    return;
                end;
                x=A.CurrentCamera or x;
            else
            end;
            K.viewport=A;
            K.activeCam=x;
            local j,M,a=K:project(T.Position);
            local B=S.shSet;
            local N=B.limDis and a>B.maxDis;
            K.onSc=M and not N;
            K.dis=((h.overridden()and h.view_frame().Position or x.CFrame.Position)-T.Position).Magnitude;
            M=h.viewport();
            if A then
            elseif  N then
            elseif  a>0.05 then
                B=(h.rt.foc or 800)*8/a;
                if j.X>-B then
                    if j.Y>-B then
                        if j.X<M.X+B then
                            if j.Y<M.Y+B then
                                o.vis=true;
                            end;
                        end;
                    end;
                end;
            end;
            if K.onSc then
                o=b.opt_flags(S,t);
                if o.hp then
                    K.hp,K.maxHp=S.getHp(K.plr,K.char);
                end;
                if o.arm then
                    K.arm=S.getArm(K.plr);
                end;
                if o.wep then
                    K.wep=S.getWep(K.plr);
                end;
                if o.mon then
                    K.mon=S.getMoney and S.getMoney(K.plr)or 0;
                end;
                if o.pn then
                    K.pn=S.getPing and S.getPing(K.plr)or 0;
                end;
                if o.ind then
                    if type(S.getIndicators)=="function"then K.indicators=S.getIndicators(K.plr,K.char,t.flashed==true);
                end;
            end;
            if t.skel then
                K:skeleton();
            else
                K.skpts=nil;
            end;
            if not(o.corn)then
                K.corn=nil;
                K._quiet=not t.skel;
                return;
            end;
            if#K.charCache==0 then
                K:rebuild();
            elseif  not(K.cacheValid)then
                K:rebuild();
            end;
            if#K.charCache==0 then
                K.onSc=false;
                return;
            end;
            N,M=h.bounds(K.charCache);
            if N then
                if not M then
                    K.onSc=false;
                    K.cacheValid=false;
                    return;
                end;
            else
                K.onSc=false;
                K.cacheValid=false;
                return;
            end;
            if A then
                K.corn=h.calc_corners_viewport(N,M,x,A);
            else
                K.corn=h.calc_corners(N,M,K._cornT,K._cornPts);
            end;
            return;
        end;
        if t.offAr then
            if not(p)then
                M=j-h.viewport()*0.5;
                M=if a<=0 then
                    -M
                else
                    M;
                    S=M.Magnitude;
                    if S>0.001 then
                        K.dir=M/S;
                        return;
                    end;
                    o=h.overridden()and h.view_frame()or x.CFrame;
                    B=Y(i(o.Position,o.RightVector,Vector3.yAxis),T.Position);
                    A=Vector2.new(B.X,B.Z);
                    N=A.Magnitude;
                    K.dir=N>0.001 and A/N or K.dir or Vector2.new(0,-1);
                end;
            end;
        end;
        O.skeleton=function(j)local h=j.char;
        if h then
            if not(j.onSc)then
                j.skpts=nil;
                return;
            end;
        else
            j.skpts=nil;
            return;
        end;
        local K=j._skparts;
        if K then
        else
            K={};
            j._skparts=K;
        end;
        if j._skchar~=h or not j.cacheValid then
            local S=b.find_part;
            j._skchar=h;
            K.hd=S(h,"Head");
            K.ur=S(h,"UpperTorso")or S(h,"Torso");
            K.lr=S(h,"LowerTorso")or S(h,"Torso");
            K.lua=S(h,"LeftUpperArm")or S(h,"Left Arm");
            K.rua=S(h,"RightUpperArm")or S(h,"Right Arm");
            K.lfa=S(h,"LeftLowerArm")or S(h,"LeftHand");
            K.rfa=S(h,"RightLowerArm")or S(h,"RightHand");
            K.lul=S(h,"LeftUpperLeg")or S(h,"Left Leg");
            K.rul=S(h,"RightUpperLeg")or S(h,"Right Leg");
            K.lll=S(h,"LeftLowerLeg")or S(h,"LeftFoot");
            K.rll=S(h,"RightLowerLeg")or S(h,"RightFoot");
        end;
        h=K.hd;
        if h then
            if not(h.Parent)then
                j.skpts=nil;
                return;
            end;
        else
            j.skpts=nil;
            return;
        end;
        local b=j._skpts;
        if b then
        else
            b={};
            j._skpts=b;
        end;
        G(b);
        b.hd=h.Position;
        local h,S,o,t,i,Y,T,x,p,A=K.ur,K.lr,K.lua,K.rua,K.lfa,K.rfa,K.lul,K.rul,K.lll,K.rll;
        if h then
            if h.Parent then
                b.ur=h.Position;
            end;
        end;
        if S then
            if S.Parent then
                b.lr=S.Position;
            end;
        end;
        if o then
            if o.Parent then
                b.lua=o.Position;
            end;
        end;
        if t then
            if t.Parent then
                b.rua=t.Position;
            end;
        end;
        if i then
            if i.Parent then
                b.lfa=i.Position;
            end;
        end;
        if Y then
            if Y.Parent then
                b.rfa=Y.Position;
            end;
        end;
        if T then
            if T.Parent then
                b.lul=T.Position;
            end;
        end;
        if x then
            if x.Parent then
                b.rul=x.Position;
            end;
        end;
        if p then
            if p.Parent then
                b.lll=p.Position;
            end;
        end;
        if A then
            if A.Parent then
                b.rll=A.Position;
            end;
        end;
        j.skpts=b;
    end;
    O.destroy=function(j)j:drop_events();
    if j.av then
        pcall(j.av.Destroy,j.av);
        j.av=nil;
    end;
    G(j.charCache);
    j.corn=nil;
    j.skpts=nil;
    j.char=nil;
    j._hd=nil;
    j.viewport=nil;
    j.activeCam=nil;
    j.indicators=nil;
end;
return O;
end;
D.B=function()local j=D.load("b");
local h=D.load("a");
local b=D.load("s");
local K=D.load("x");
local S=D.load("p");
local o=j.workspace;
local t=j.lp;
local G=b.white;
local i=math.min;
local Y=math.max;
local O,T,x=Vector3.new,{["Counter-Terrorists"]=true,CT=true},{};
x.UpperTorso=O(1,1.04,1);
x.LowerTorso=O(0.95,1.5,1);
x.Torso=O(1,1,1);
local p=Enum.AdornShading and Enum.AdornShading.XRay or nil;
local A=Enum.AdornCullingMode and Enum.AdornCullingMode.Never or nil;
if type(setfflag)=="function"then pcall(setfflag,"AdornShadingAPI","True");
end;
local M,a;
local function B()local N=o.CurrentCamera;
if not(N)then
    return nil;
end;
if if M then
    not M.Parent
else
    not M then
        M=Instance.new("Folder");
        M.Parent=N;
        h.own(M);
        a=Instance.new("Part");
        local h=a;
        h.Size=Vector3.one;
        a.Anchored=true;
        a.CanCollide=false;
        a.CanQuery=false;
        a.CanTouch=false;
        a.CastShadow=false;
        a.Massless=true;
        a.Locked=true;
        a.Transparency=1;
        a.Parent=M;
    elseif  M.Parent~=N then
        M.Parent=N;
    end;
    N=M;
    return N;
end;
local h=Vector3.one*0.004;
local N=CFrame.new();
local I,R,n,E=Vector3.zero,false,0,{};
E.__index=E;
E.begin_frame=function(d)local w=o.CurrentCamera;
if not(w)then
    return false;
end;
if not(B())then
    return false;
end;
local o=w.CFrame;
a.CFrame=o;
N=o:Inverse();
I=o.Position;
n+=d or 0;
R=n>=0.6;
if R then
    n=0;
end;
return true;
end;
local function o(B)local n=tonumber(B.chamsGlow)or 4;
return if n<1 then
    1
else
    n;
end;
local function B(n,d)return Color3.new(n.R*d,n.G*d,n.B*d);
end;
local n=b.body_parts;
local function d(w,P)if w.Parent~=P then
    return false;
elseif  not(n[w.Name])then
    return false;
end;
if not(w:IsA("BasePart"))then
    return false;
end;
P=w.Size;
return P.X>0.05 and P.Y>0.05 and P.Z>0.05;
end;
local function n(w)local P=w:FindFirstChildOfClass("SpecialMesh");
if P then
    w=P.Scale;
    if typeof(w)=="Vector3"then return w;
end;
end;
return nil;
end;
local function w(P,r)local L,Z=P.Size,P.Name;
local X=L;
if Z=="Head"then local q=n(P);
L=if q then
    X*q
else
    X;
    return if r~=1 then
        L*r
    else
        L;
    end;
    L=n(P);
    if L then
        return X*L;
    end;
    r=x[Z];
    if r then
        return X*r;
    end;
    Z,r,P=X.X,X.Y,X.Z;
    if r>=Z then
        if r>=P then
            return O(Z*1,r*1.08,P*1);
        end;
    end;
    if Z>=r then
        if Z>=P then
            return O(Z*1.08,r*1,P*1);
        end;
    end;
    return O(Z*1,r*1,P*1.08);
end;
E.new=function(O,x)return setmetatable({plr=O,itf=x,parts={},slots=j.weak(),links={},charRef=nil,shown=false,armed=false,fill_col=nil,glow_col=nil,head_trim=1},E);
end;
E.drop_part=function(j,O)local x=j.slots[O];
if not(x)then
    return;
end;
j.slots[O]=nil;
if x.glow then
    pcall(x.glow.Destroy,x.glow);
end;
if x.fill then
    pcall(x.fill.Destroy,x.fill);
end;
end;
local function j(O)local x=Instance.new("BoxHandleAdornment");
x.Adornee=a;
x.Transparency=0;
x.ZIndex=O;
x.Visible=false;
if p then
    x.Shading=p;
end;
if A then
    x.AdornCullingMode=A;
end;
x.Parent=M;
return x;
end;
E.add_part=function(O,x)if O.slots[x]then
    return;
elseif  not(d(x,O.charRef))then
    return;
end;
local p={glow=nil,fill=nil,base=w(x,O.head_trim),size=x.Size};
if O.armed then
    local A,a=j(0),j(1);
    A.Color3=O.glow_col or G;
    a.Color3=O.fill_col or G;
    A.Visible=O.shown;
    a.Visible=O.shown;
    p.glow=A;
    p.fill=a;
    O.fade=nil;
end;
local A=#O.parts+1;
O.parts[A]=x;
O.slots[x]=p;
end;
E.arm=function(O)if O.armed then
    return;
end;
O.armed=true;
local x,p,A,a=O.parts,O.slots,O.fill_col or G,O.glow_col or G;
for n=1,#x,1 do
    O=p[x[n]];
    if O then
        if not(O.fill)then
            local x,p=j(0),j(1);
            x.Color3=a;
            p.Color3=A;
            x.Visible=false;
            p.Visible=false;
            O.glow=x;
            O.fill=p;
        end;
    end;
end;
end;
E.clear=function(j)local O=j.links;
for x=#O,1,-1 do
    pcall(O[x].Disconnect,O[x]);
    O[x]=nil;
end;
O=j.parts;
for x=#O,1,-1 do
    j:drop_part(O[x]);
    O[x]=nil;
end;
table.clear(j.slots);
j.charRef=nil;
j.shown=false;
j.armed=false;
j.fade=nil;
end;
E.bind=function(j,O)j:clear();
if not O or not O.Parent then
    return;
end;
j.charRef=O;
j.head_trim=T[j.itf.getTeam(j.plr)]and 0.88 or 1;
local T=O:GetChildren();
for x=1,#T,1 do
    j:add_part(T[x]);
end;
T=j.links;
T[#T+1]=O.ChildAdded:Connect(function(x)if j.charRef==O then
    j:add_part(x);
end;
end);
T[#T+1]=O.ChildRemoved:Connect(function(T)if j.charRef==O then
    j:drop_part(T);
end;
end);
end;
E.rescan=function(j)if not(j.charRef)then
    return;
end;
local O,T,x=j.parts,j.slots,0;
for p=1,#O,1 do
    local A=O[p];
    p=A and T[A];
    if A then
        if A.Parent then
            if p then
                local T=x+1;
                O[T]=A;
                local a=A.Size;
                if p.size~=a then
                    p.size=a;
                    p.base=w(A,j.head_trim);
                end;
                x=T;
            else
                if A then
                    j:drop_part(A);
                end;
            end;
        else
            if A then
                j:drop_part(A);
            end;
        end;
    else
        if A then
            j:drop_part(A);
        end;
    end;
end;
for j=#O,x+1,-1 do
    O[j]=nil;
end;
end;
E.set_shown=function(j,O)j.shown=O;
local T,x=j.parts,j.slots;
for p=1,#T,1 do
    j=x[T[p]];
    if j then
        if j.fill then
            j.glow.Visible=O;
            j.fill.Visible=O;
        end;
    end;
end;
end;
E.recolor=function(j,O,T)j.fill_col=O;
j.glow_col=T;
local x,p=j.parts,j.slots;
for A=1,#x,1 do
    j=p[x[A]];
    if j then
        if j.fill then
            j.fill.Color3=O;
            j.glow.Color3=T;
        end;
    end;
end;
end;
E.update=function(j)local O=j.itf;
local T=K.shared_for(O,j.plr);
local K,x=T.opt,T.char;
local p=T.en and K and K.chams and x and x.Parent and j.plr~=t;
if if p then
    not M
else
    not p then
        if j.charRef then
            j:clear();
        end;
        return;
    end;
    if j.charRef~=x then
        j:bind(x);
    end;
    if R then
        j:rescan();
    end;
    T,p=j.parts,j.slots;
    local t,A=#T;
    for M=1,t,1 do
        x=T[M];
        if x then
            if x.Parent then
                A=x;
                break;
            end;
        end;
    end;
    x=A~=nil;
    if x then
        local M=O.shSet;
        local a=tonumber(M.maxDis);
        if a then
            if M.limDis then
                local M=I;
                x=if(M-A.Position).Magnitude>a then
                    false
                else
                    x;
                else
                end;
            else
            end;
        else
        end;
        if not x then
            if j.shown then
                j:set_shown(false);
            end;
            return;
        end;
        if not(j.armed)then
            j:arm();
        end;
        if not(j.shown)then
            j:set_shown(true);
        end;
        O=b.parse_col(j,K.chamsOCol[1])or G;
        x=B(O,o(K));
        if j.fill_col~=O then
            j:recolor(O,x);
        elseif  j.glow_col~=x then
            j:recolor(O,x);
        end;
        K=S.fade(j.plr);
        if j.fade~=K then
            j.fade=K;
            x=1-K;
            for b=1,t,1 do
                O=p[T[b]];
                if O then
                    if O.fill then
                        O.fill.Transparency=x;
                        O.glow.Transparency=x;
                    end;
                end;
            end;
        end;
        for b=1,t,1 do
            K=T[b];
            x=K and p[K];
            if x then
                if K.Parent then
                    j=N;
                    b=j*K.CFrame;
                    O=b.Position;
                    local j=i(0.6/Y(O.Magnitude,0.001),1);
                    local K,S,o=CFrame.new(O*j)*(b-O),(x.base*j):Max(h),x.fill;
                    o.CFrame=K;
                    o.Size=S;
                    j=x.glow;
                    j.CFrame=K;
                    j.Size=S*1.12;
                end;
            end;
        end;
    end;
    E.destroy=function(j)j:clear();
end;
return E;
end;
D.C=function()local j,h=D.load("b"),D.load("s");
local b=D.load("x");
local K=j.lp;
local j=h.white;
local S,o=Enum.HighlightDepthMode.AlwaysOnTop,{};
o.__index=o;
o.new=function(t,G)return setmetatable({plr=t,itf=G,inst=nil,char=nil,root=nil,links={},dirty=false,on=false,fc=nil,oc=nil,ft=nil,ot=nil},o);
end;
o.drop_links=function(t)local G=t.links;
for i=#G,1,-1 do
    t=G[i];
    G[i]=nil;
    pcall(t.Disconnect,t);
end;
end;
o.watch=function(t,G)t:drop_links();
if not(G)then
    return;
end;
local i=t.links;
local function Y()t.dirty=true;
end;
i[1]=G.ChildAdded:Connect(Y);
i[2]=G.ChildRemoved:Connect(Y);
end;
o.hide=function(t)local G=t.inst;
if t.on then
    t.on=false;
    if G then
        G.Enabled=false;
    end;
elseif  G then
    if G.Enabled then
        t.on=false;
        if G then
            G.Enabled=false;
        end;
    end;
end;
end;
o.unbind=function(t)t:hide();
t:drop_links();
t.char=nil;
t.root=nil;
t.dirty=false;
local G=t.inst;
if G then
    G.Adornee=nil;
end;
end;
o.ensure=function(t)local G,i=t.inst,h.holder;
if G then
    if G.Parent==i then
        return G;
    end;
end;
if G then
    pcall(G.Destroy,G);
end;
G=Instance.new("Highlight");
G.Enabled=false;
G.DepthMode=S;
G.Parent=i;
t.inst=G;
t.char=nil;
t.on=false;
t.fc=nil;
t.oc=nil;
t.ft=nil;
t.ot=nil;
return G;
end;
o.update=function(S)local t=S.itf;
local G=b.shared_for(t,S.plr);
local b,i,Y=G.opt,G.char,G.en;
if(if Y then
    not b
else
    not Y)or not b.hlt or not i or not i.Parent or S.plr==K then
        if S.char then
            S:unbind();
        end;
        return;
    end;
    Y,G=S:ensure(),S.root;
    if S.char~=i then
        S.char=i;
        G=i:FindFirstChild("HumanoidRootPart")or i:FindFirstChild("Head");
        S.root=G;
        S.dirty=false;
        S:watch(i);
        Y.Adornee=i;
    else
        if if G then
            G.Parent~=i
        else
            not G then
                G=i:FindFirstChild("HumanoidRootPart")or i:FindFirstChild("Head");
                S.root=G;
                S.dirty=G~=nil;
            else
            end;
            if S.dirty or Y.Adornee~=i then
                S.dirty=false;
                Y.Adornee=nil;
                Y.Adornee=i;
                S.on=false;
            end;
        end;
        if not G then
            S:hide();
            return;
        end;
        i=t.shSet;
        if i.limDis then
            t=tonumber(i.maxDis);
            if t then
                if(h.view_frame().Position-G.Position).Magnitude>t then
                    S:hide();
                    return;
                end;
            end;
        end;
        G,t=b.hltFCol,b.hltOCol;
        local b,K,i,O=h.parse_col(S,G[1])or j,h.parse_col(S,t[1])or j,1-(tonumber(G[2])or 0.5),1-(tonumber(t[2])or 1);
        if S.fc~=b then
            S.fc=b;
            Y.FillColor=b;
        end;
        if S.oc~=K then
            S.oc=K;
            Y.OutlineColor=K;
        end;
        if S.ft~=i then
            S.ft=i;
            Y.FillTransparency=i;
        end;
        if S.ot~=O then
            S.ot=O;
            Y.OutlineTransparency=O;
        end;
        if S.on then
            if not(Y.Enabled)then
                S.on=true;
                Y.Enabled=true;
            end;
        else
            S.on=true;
            Y.Enabled=true;
        end;
    end;
    o.destroy=function(j)j:drop_links();
    local h=j.inst;
    j.inst=nil;
    j.char=nil;
    j.root=nil;
    j.dirty=false;
    j.on=false;
    if h then
        pcall(h.Destroy,h);
    end;
end;
return o;
end;
D.D=function()local j=D.load("s");
local h=D.load("v");
local b=D.load("z");
local K=j.white;
local S=Color3.new();
local o,t=math.round,{};
t.__index=t;
t.new=function(G,i)i=assert(i,"No options");
i.en=i.en==nil and true or i.en;
i.txt=i.txt or"{name}";
i.txtCol=i.txtCol or{K,1};
i.txtOut=i.txtOut==nil and true or i.txtOut;
i.txtOCol=i.txtOCol or S;
i.txtSz=i.txtSz or 13;
i.txtFnt=i.txtFnt or 3;
i.limDis=i.limDis or false;
i.maxDis=i.maxDis or 150;
i.txtGrd=i.txtGrd or false;
i.txtGrdCol=i.txtGrdCol or{K,Color3.new(1,0,0)};
return setmetatable({inst=assert(G,"No instance"),opt=i,ph=math.random(),dead=false},t);
end;
t.update=function(K)end;
t.draw=function(K)if K.dead then
    return;
end;
local S=K.inst;
if S then
    if not(S.Parent)then
        K.dead=true;
        return;
    end;
else
    K.dead=true;
    return;
end;
local G=K.opt;
if not(G.en)then
    return;
end;
local i,Y=pcall(S.GetPivot,S);
if not(i)then
    return;
end;
i=Y.Position;
local Y,O,T=j.to_screen(i);
if Y then
    if not(O)then
        return;
    end;
else
    return;
end;
if G.limDis then
    if T>G.maxDis then
        return;
    end;
end;
local j,O,x=G.txt:gsub("{name}",S.Name):gsub("{distance}",o(T)):gsub("{position}",tostring(i)),G.txtSz,G.txtOut and G.txtOCol or nil;
if G.txtGrd then
    b.grad_text(j,Y.X,Y.Y,O,x,G.txtCol[2],G.txtGrdCol[1],G.txtGrdCol[2],K.ph);
elseif  x then
    h.outlined_text(Y,O,G.txtCol[1],G.txtCol[2],x,G.txtCol[2],j,true);
else
    h.text(Y,O,G.txtCol[1],G.txtCol[2],j,true);
end;
end;
t.destroy=function(j)j.dead=true;
j.inst=nil;
end;
return t;
end;
D.E=function()return{shSet={tSz=13,tFnt=3,limDis=false,maxDis=150,useTeam=false},allowlocal=false,tSet={en={en=false,dPos="bottom",wPos="bottom",monPos="right",pnPos="right",armMax=100,box=false,boxType="Static",boxCol={Color3.new(1,0,0),1},boxO=true,boxOCol={Color3.new(),1},boxF=false,boxFCol={Color3.new(1,0,0),0.5},boxGrd=false,boxGrdCol={Color3.new(1,0,0),Color3.new(0,0,1)},boxFGrd=false,boxFGrdCol={Color3.new(1,0,0),Color3.new(0,0,1)},hb=false,hbSide="left",hlCol=Color3.new(0,1,0),dyCol=Color3.new(1,0,0),hbo=true,hboCol={Color3.new(),0.5},hbCol={Color3.new(0,1,0),1},hbGrd=false,hbGrdCol={Color3.new(0,1,0),Color3.new(1,0,0)},ht=false,htCol={Color3.new(1,1,1),1},htOut=true,htOCol=Color3.new(),htGrd=false,htGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},ab=false,abSide="right",abCol={Color3.fromRGB(0,150,255),1},abo=true,aboCol={Color3.new(),0.5},abGrd=false,abGrdCol={Color3.fromRGB(0,150,255),Color3.fromRGB(0,60,200)},at=false,atCol={Color3.new(1,1,1),1},atOut=true,atOCol=Color3.new(),b3d=false,b3dCol={Color3.new(1,0,0),1},name=false,nCol={Color3.new(1,1,1),1},nOut=true,nOCol=Color3.new(),nGrd=false,nGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},av=false,wep=false,wCol={Color3.new(1,1,1),1},wOut=true,wOCol=Color3.new(),wGrd=false,wGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},wepIcon=false,wepIconCol={Color3.new(1,1,1),1},wepIconPos="bottom",wepIconSz=16,mon=false,monCol={Color3.new(1,1,1),1},monOut=true,monOCol=Color3.new(),monGrd=false,monGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},pn=false,pnCol={Color3.new(1,1,1),1},pnOut=true,pnOCol=Color3.new(),pnGrd=false,pnGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},bomb=false,bombCol={Color3.fromRGB(255,95,70),1},bombGrd=false,bombGrdCol={Color3.fromRGB(255,95,70),Color3.fromRGB(255,95,70)},bombPos="right",scope=false,scopeCol={Color3.fromRGB(90,170,255),1},scopeGrd=false,scopeGrdCol={Color3.fromRGB(90,170,255),Color3.fromRGB(90,170,255)},scopePos="right",flashed=false,flashedCol={Color3.fromRGB(255,220,70),1},flashedGrd=false,flashedGrdCol={Color3.fromRGB(255,220,70),Color3.fromRGB(255,220,70)},flashedPos="right",defuse=false,defuseCol={Color3.fromRGB(90,220,255),1},defuseGrd=false,defuseGrdCol={Color3.fromRGB(90,220,255),Color3.fromRGB(90,220,255)},defusePos="right",dis=false,dCol={Color3.new(1,1,1),1},dOut=true,dOCol=Color3.new(),dGrd=false,dGrdCol={Color3.new(1,1,1),Color3.new(1,0,0)},tr=false,trOrg="Bottom",trCol={Color3.new(1,0,0),1},tro=true,troCol={Color3.new(),1},offAr=false,offArCol={Color3.new(1,1,1),1},offArSz=22,offArPad=18,offArSmooth=0.08,chams=false,chamsGlow=4,chamsFCol={Color3.new(1,1,1),0.5},chamsOCol={Color3.new(1,1,1),0},chamsWall=false,chamsFWCol={Color3.fromRGB(20,20,20),0.5},chamsOWCol={Color3.new(),0},matChams=false,matChamsType="ForceField",matChamsStyle="Chromatic",matChamsCol=Color3.new(1,1,1),matChamsVisCol={Color3.new(1,1,1),0},matChamsOccCol={Color3.new(0.3,0.3,0.3),0},hlt=false,hltFCol={Color3.new(1,1,1),0.5},hltOCol={Color3.new(1,1,1),1},skel=false,skelCol={Color3.new(1,1,1),1},gskel=false,gskelCol={Color3.new(1,0,0),0.5}},fr={en=false,box=false,boxCol={Color3.new(0,1,0),1},boxO=true,boxOCol={Color3.new(),1},boxF=false,boxFCol={Color3.new(0,1,0),0.5},hb=false,hlCol=Color3.new(0,1,0),dyCol=Color3.new(1,0,0),hbo=true,hboCol={Color3.new(),0.5},ht=false,htCol={Color3.new(1,1,1),1},htOut=true,htOCol=Color3.new(),b3d=false,b3dCol={Color3.new(0,1,0),1},name=false,nCol={Color3.new(1,1,1),1},nOut=true,nOCol=Color3.new(),wep=false,wCol={Color3.new(1,1,1),1},wOut=true,wOCol=Color3.new(),wepIcon=false,wepIconCol={Color3.new(1,1,1),1},wepIconPos="bottom",wepIconSz=16,bomb=false,bombCol={Color3.fromRGB(255,95,70),1},bombGrd=false,bombGrdCol={Color3.fromRGB(255,95,70),Color3.fromRGB(255,95,70)},bombPos="right",scope=false,scopeCol={Color3.fromRGB(90,170,255),1},scopeGrd=false,scopeGrdCol={Color3.fromRGB(90,170,255),Color3.fromRGB(90,170,255)},scopePos="right",flashed=false,flashedCol={Color3.fromRGB(255,220,70),1},flashedGrd=false,flashedGrdCol={Color3.fromRGB(255,220,70),Color3.fromRGB(255,220,70)},flashedPos="right",defuse=false,defuseCol={Color3.fromRGB(90,220,255),1},defuseGrd=false,defuseGrdCol={Color3.fromRGB(90,220,255),Color3.fromRGB(90,220,255)},defusePos="right",dis=false,dCol={Color3.new(1,1,1),1},dOut=true,dOCol=Color3.new(),tr=false,trOrg="Bottom",trCol={Color3.new(0,1,0),1},tro=true,troCol={Color3.new(),1},offAr=false,offArCol={Color3.new(1,1,1),1},offArSz=22,offArPad=18,offArSmooth=0.08,chams=false,chamsGlow=4,chamsFCol={Color3.new(1,1,1),0.5},chamsOCol={Color3.new(1,1,1),0},chamsWall=false,chamsFWCol={Color3.fromRGB(20,20,20),0.5},chamsOWCol={Color3.new(),0},matChams=false,matChamsType="ForceField",matChamsStyle="Chromatic",matChamsCol=Color3.new(1,1,1),matChamsVisCol={Color3.new(1,1,1),0},matChamsOccCol={Color3.new(0.3,0.3,0.3),0},hlt=false,hltFCol={Color3.new(1,1,1),0.5},hltOCol={Color3.new(1,1,1),1}}}};
end;
D.F=function()local j=D.load("b");
local h=D.load("a");
local b=D.load("s");
local K=D.load("t");
local S=D.load("v");
local o=D.load("w");
local t=D.load("z");
local G=D.load("A");
local i=D.load("B");
local Y=D.load("C");
local O=D.load("D");
local T,x=D.load("E"),D.load("p");
local p=D.load("g");
local A=j.players;
local M=j.workspace;
local a=j.http;
local B=j.lp;
local N=math.floor;
local I,R=os.clock,{};
R["Counter-Terrorists"]=Color3.fromRGB(120,170,255);
R.Terrorists=Color3.fromRGB(230,170,60);
R.CT=Color3.fromRGB(120,170,255);
R.T=Color3.fromRGB(230,170,60);
local n={};
n.ViewResolver=b.resolver;
n._loaded=false;
n._objCache={};
n._clones={};
n.wlist=T.wlist or{};
n.shSet=T.shSet;
n.allowlocal=T.allowlocal==true;
n.tSet=T.tSet;
local T,E,d={},0,0;
local function w()return M:FindFirstChild("Characters");
end;
local function P(r)return r.Character;
end;
local function r(L)return typeof(L)=="Instance"and L.Parent~=nil and L:IsDescendantOf(M)and L:GetAttribute("ClientCharacterPresentationVisible")~=false;
end;
local function M(L)if not(L)then
    return nil;
end;
local Z,X=pcall(P,L);
if Z then
    if r(X)then
        return X;
    end;
end;
X=L.Name;
if type(X)=="string"then L=w();
if L then
    Z=L:FindFirstChild(X);
    if r(Z)then
        return Z;
    end;
end;
end;
return nil;
end;
local function w(P)if not(P)then
    return nil;
end;
local L,Z=pcall(P.GetAttribute,P,"Team");
if L then
    if type(Z)=="string"then if Z~=""then return Z;
end;
end;
end;
return nil;
end;
local P,L={},0;
local function Z(X)return a:JSONDecode(X);
end;
local function a(X)if type(X)~="string"then return nil;
elseif  X==""then return nil;
end;
local q=P[X];
if q~=nil then
    return q or nil;
end;
local q,U=pcall(Z,X);
if L>500 then
    table.clear(P);
    L=0;
end;
L+=1;
if q then
    if type(U)=="table"then P[X]=U;
    return U;
end;
end;
P[X]=false;
return nil;
end;
local Z=j.weak();
n.getIndicators=function(X,q,U)local z=Z[X];
if z then
else
    z={bomb=false,scope=false,flashed=false,defuse=false};
    Z[X]=z;
end;
if typeof(X)~="Instance"then if not(p.is(X))then
    z.bomb=false;
    z.scope=false;
    z.flashed=false;
    z.defuse=false;
    return z;
end;
end;
local Z=X:GetAttribute("Slot5");
if z.slot5~=Z then
    z.slot5=Z;
    local J=a(Z);
    z.bomb=J~=nil and J.Weapon=="C4";
end;
z.scope=(tonumber(X:GetAttribute("ScopeIncrement"))or 0)>0;
z.defuse=X:GetAttribute("IsDefusingBomb")==true;
if not(U)then
    z.flashed=false;
    return z;
end;
Z=I();
if z.char~=q or Z>=(z.refresh or 0)then
    z.char=q;
    z.refresh=Z+0.05;
    z.flashed=false;
    U=z.animator;
    if if U then
        U.Parent==nil
    else
        not U then
            U=q and(q:FindFirstChildWhichIsA("Animator",true));
            z.animator=U;
        else
        end;
        if U then
            local Z,q=pcall(U.GetPlayingAnimationTracks,U);
            if Z then
                for Z=1,#q,1 do
                    X=q[Z];
                    Z=X.Animation;
                    if X.IsPlaying then
                        if Z then
                            if Z.AnimationId=="rbxassetid://101513162753523"then z.flashed=true;
                            break;
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
return z;
end;
n.getChar=function(Z)local X=x.char(Z);
if X==false then
    return nil;
end;
local q=n._clones[Z];
if q then
    X=q.model;
    if X then
        if not(X.Parent)then
            return nil;
        end;
    else
        return nil;
    end;
else
    if X==nil then
        X=(M(Z));
    else
        if not(x.ghost(X))then
            if not(r(X))then
                return nil;
            end;
        end;
    end;
end;
if X then
    if X:GetAttribute("CharacterType")~="PlayerCustomCharacter"then return nil;
end;
else
    return nil;
end;
q,Z=pcall(X.GetAttribute,X,"Dead");
if q then
    if Z==true then
        return nil;
    end;
end;
return X;
end;
n.isFr=function(r)if not(r)then
    return false;
end;
if r==B then
    return true;
end;
local Z=b.frame();
if n._mtFrame~=Z then
    n._mtFrame=Z;
    n._mt=w(B);
end;
local B,Z=n._mt,w(r);
if B then
    if not(Z)then
        return false;
    end;
else
    return false;
end;
return B==Z;
end;
n.getTC=function(B)local r=w(B);
return r and R[r]or nil;
end;
n.getTeam=function(B)return w(B);
end;
n.getHp=function(B,R)R=R or B and(M(B));
if not(R)then
    return 0,100;
end;
if R:GetAttribute("Dead")==true then
    return 0,R:GetAttribute("MaxHealth")or 100;
end;
local M,B=R:GetAttribute("Health"),R:GetAttribute("MaxHealth");
return if type(M)~="number"then 100
else
    M,if type(B)~="number"then 100
else
    if B<=0 then
        100
    else
        B;
    end;
    n.getArm=function(M)if not(M)then
        return 0;
    end;
    local B=a(M:GetAttribute("Armor"));
    if B then
        if type(B.Health)=="number"then return B.Health;
    end;
end;
return 0;
end;
n.getWep=function(M)if not(M)then
    return"";
end;
local B=a(M:GetAttribute("CurrentEquipped"));
if B then
    if type(B.Name)=="string"then return B.Name;
end;
end;
return"";
end;
n.getPing=function(M)if not(M)then
    return 0;
end;
local a=M:GetAttribute("Ping");
return type(a)=="number"and N(a+0.5)or 0;
end;
n.getMoney=function(M)if not(M)then
    return 0;
end;
local a=M:GetAttribute("Money");
return type(a)=="number"and N(a+0.5)or 0;
end;
local function M(a,B,N,R,w)local r={key=a,state=B,cham=N,kind=R,hl=w};
T[#T+1]=r;
n._objCache[a]=r;
return r;
end;
local function a(B)local N=n._objCache[B];
if not(N)then
    return;
end;
n._objCache[B]=nil;
for R=1,#T,1 do
    if T[R]==N then
        B=#T;
        T[R]=T[B];
        T[B]=nil;
        break;
    end;
end;
if N.state then
    if N.state.destroy then
        pcall(N.state.destroy,N.state);
    end;
end;
if N.cham then
    pcall(N.cham.destroy,N.cham);
end;
if N.hl then
    pcall(N.hl.destroy,N.hl);
end;
end;
local function B(N)if n._objCache[N]then
    return;
end;
M(N,G.new(N,n),i.new(N,n),"player",Y.new(N,n));
end;
local function Y(N)a(N);
end;
n.AddInst=function(N,R)if n._objCache[N]then
    return n._objCache[N].state;
end;
local w=O.new(N,R);
M(N,w,nil,"inst");
return w;
end;
n.AddClone=function(O,N,R)if n._loaded then
    if O then
        if not(N)then
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
local w={Name=N.Name,DisplayName=N.DisplayName,UserId=N.UserId,Character=O,Parent=A};
n._clones[w]={model=O,real=N,viewport=R};
E+=1;
M(w,G.new(w,n),nil,"clone");
return w;
end;
n.RemoveClone=function(G)if G then
    if not(n._clones[G])then
        return;
    end;
else
    return;
end;
n._clones[G]=nil;
E-=1;
if E<0 then
    E=0;
end;
a(G);
end;
n.UpdateClone=function(G,O)local M=G and n._clones[G];
if not(M)then
    return;
end;
M.model=O;
G.Character=O;
end;
local G,O=false,false;
local function M(a)S.scale(1);
a:draw();
end;
local function a(N)local R=N.state;
R:update();
S.scale(x.fade(R.plr));
t.draw(R);
S.scale(1);
R=N.cham;
if R then
    if G then
        R:update();
    end;
end;
R=N.hl;
if R then
    if O then
        R:update();
    end;
end;
end;
local function t()for x=1,#T,1 do
    local N=T[x];
    if N.kind=="inst"then pcall(M,N.state);
else
    pcall(a,N);
end;
end;
end;
local function x()for M=1,#T,1 do
    local a=T[M].hl;
    if a then
        pcall(a.unbind,a);
    end;
end;
end;
local function M()for a=1,#T,1 do
    local N=T[a].cham;
    if N then
        pcall(N.clear,N);
    end;
end;
end;
local function a()if not(n._loaded)then
    return;
end;
local N,R=n.tSet.en,n.tSet.fr;
local w,r=N.en,R.en;
if w then
elseif  r then
elseif  E==0 then
    if O then
        O=false;
        x();
    end;
    if G then
        G=false;
        M();
    end;
    return;
end;
local Z,X=(w and N.chams or r and R.chams)and true or false,(w and N.hlt or r and R.hlt)and true or false;
if G then
    if not(Z)then
        M();
    end;
end;
if O then
    if not(X)then
        x();
    end;
end;
G,O=Z,X;
w=I();
Z=d>0 and w-d or 0;
d=w;
b.begin_frame();
K.mask_step();
o.open();
if G then
    i.begin_frame(Z);
end;
t();
S.scale(1);
o.close();
end;
n.step=a;
local function b()for t=1,#T,1 do
    local i=T[t];
    t=i.state;
    if i.kind~="inst"then if t.validate then
        if not(t:validate())then
            t.cacheValid=false;
        end;
    end;
end;
end;
end;
n.Load=function()if n._loaded then
    return;
end;
n._loaded=true;
local t=A:GetPlayers();
for i=1,#t,1 do
    B(t[i]);
end;
local t,i=p.list();
for x=1,i,1 do
    B(t[x]);
end;
h.connect(A.PlayerAdded,B);
h.connect(A.PlayerRemoving,Y);
p.on(function(t)if n._loaded then
    B(t);
end;
end,Y);
S.run(a);
local S=0;
h.connect(j.run.Heartbeat,function(j)S+=j;
if S<0.1 then
    return;
end;
S=0;
b();
end);
end;
n.Unload=function()if not(n._loaded)then
    return;
end;
n._loaded=false;
for j=#T,1,-1 do
    local b=T[j];
    T[j]=nil;
    if b.state then
        if b.state.destroy then
            pcall(b.state.destroy,b.state);
        end;
    end;
    if b.cham then
        pcall(b.cham.destroy,b.cham);
    end;
    if b.hl then
        pcall(b.hl.destroy,b.hl);
    end;
end;
G,O=false,false;
table.clear(n._objCache);
table.clear(n._clones);
table.clear(P);
L,E=0,0;
for j=#n.wlist,1,-1 do
    n.wlist[j]=nil;
end;
o.purge();
K.purge();
end;
h.teardown(n.Unload);
return n;
end;
D.G=function()local j,h,b=D.load("q"),D.load("e"),D.load("F");
local K=D.load("i");
local S=j.white;
local o=j.black;
local t=b.tSet.en;
local G,i,Y=b.tSet.fr,{"bottom","left","right"},{"left","right","top","bottom"};
local function O(T)local x={"box","hb","ab","n","w","d","mon","pn","bomb","scope","flashed","defuse","ht"};
for p,p in x,nil,nil do
    T[p.."Col"]={S,1};
    T[p.."GrdCol"]={S,S};
end;
T.boxOCol={o,1};
T.boxFCol={S,0.3};
T.boxFGrdCol={S,S};
T.hboCol={o,0.5};
T.aboCol={o,0.5};
T.wepIconCol={S,1};
T.skelCol={S,1};
T.chamsFCol={S,0};
T.chamsOCol={o,0};
T.hlCol=S;
T.dyCol=S;
end;
O(t);
O(G);
G.bomb=nil;
G.defuse=nil;
G.scope=nil;
local T={bomb=true,defuse=true,scope=true};
setmetatable(G,{__index=function(x,x)if T[x]then
    return false;
end;
return nil;
end,__newindex=function(x,p,A)if not(T[p])then
    rawset(x,p,A);
end;
end
});
b.shSet.useTeam=false;
local function T(x)return function(p)t[x]=p;
end;
end;
local function x(p)return function(A)t[p][1]=A;
end;
end;
local function p(A)return function(M)t[A.."Col"][1]=M;
t[A.."GrdCol"][1]=M;
end;
end;
local function A(M)return function(a)t[M.."GrdCol"][2]=a;
end;
end;
O=h.tabs.visuals:page({name="players",cols=3});
local M,a,B=O:section({name="esp"}),O:section({name="player",side=2}),O:section({name="flags",side=3});
local N=M:toggle({name="enable",flag="vis.on",cb=function(I)t.en=I;
if I then
    if not(b._loaded)then
        b.Load();
    end;
end;
end
});
h=M:toggle({name="tracker",flag="vis.track",default=true,cb=function(I)K.vis=I;
end
});
h:slider({flag="vis.trackmem",min=2,max=120,default=30,suffix="s",sw=56,cb=function(I)K.mem=I;
end
}):dep(h);
h=M:toggle({name="arrows",flag="vis.arrow",cb=T("offAr")}):dep(N);
h:color({flag="vis.arrowcol",default=S,cb=x("offArCol")});
h:settings():slider({name="size",flag="vis.arrowsz",min=16,max=64,default=22,suffix="px",cb=T("offArSz")});
h=M:toggle({name="chams",flag="vis.chams",cb=T("chams")}):dep(N);
h:color({flag="vis.chamscol",default=S,cb=function(K)t.chamsOCol[1]=K;
t.chamsFCol[1]=K;
end
});
h:settings():slider({name="brightness",flag="vis.chamsglow",min=1,max=12,dec=1,default=4,cb=T("chamsGlow")});
h=M:toggle({name="highlight",flag="vis.hlt",cb=T("hlt")}):dep(N):settings();
h:colorpicker({name="fill",flag="vis.hltfcol",default=S,alpha=0.5,cb=function(K,I)t.hltFCol[1],t.hltFCol[2]=K,I;
end
});
h:colorpicker({name="outline",flag="vis.hltocol",default=S,cb=function(K,I)t.hltOCol[1],t.hltOCol[2]=K,I;
end
});
local function K(I,R,n,E,d,w,P)local r=I:toggle({name=R,flag=n,cb=T(E)}):dep(N);
r:color({flag=n.."col",default=S,cb=p(d)});
E=r:settings();
if w then
    E:dropdown({name="side",flag=n..w,values=w=="pos"and i or Y,default=P,cb=T(d..(w=="pos"and"Pos"or"Side"))});
end;
E:toggle({name="gradient",flag=n.."grd",cb=T(d.."Grd")}):color({flag=n.."col2",default=S,cb=A(d)});
return r,E;
end;
h=a:toggle({name="box",flag="vis.box",cb=T("box")}):dep(N);
h:color({flag="vis.boxcol",default=S,cb=p("box")});
O=h:settings();
O:dropdown({name="style",flag="vis.boxstyle",values={"static","corners"},default="static",cb=function(Y)t.boxType=Y=="corners"and"Corners"or"Static";
end
});
O:toggle({name="gradient",flag="vis.boxgrd",cb=T("boxGrd")}):color({flag="vis.boxcol2",default=S,cb=A("box")});
O:toggle({name="outline",flag="vis.boxout",default=true,cb=T("boxO")}):color({flag="vis.boxoutcol",default=o,cb=x("boxOCol")});
O:toggle({name="fill",flag="vis.boxfill",cb=T("boxF")}):color({flag="vis.boxfillcol",default=S,cb=p("boxF")});
O:toggle({name="fill gradient",flag="vis.boxfillgrd",cb=T("boxFGrd")}):color({flag="vis.boxfillcol2",default=S,cb=A("boxF")});
a:toggle({name="skeleton",flag="vis.skel",cb=T("skel")}):dep(N):color({flag="vis.skelcol",default=S,cb=x("skelCol")});
K(a,"name","vis.name","name","n");
M,O=K(a,"health","vis.hp","hb","hb","side","left");
O:toggle({name="text",flag="vis.ht",cb=T("ht")}):color({flag="vis.htcol",default=S,cb=p("ht")});
O:toggle({name="text gradient",flag="vis.htgrd",cb=T("htGrd")}):color({flag="vis.htcol2",default=S,cb=A("ht")});
K(a,"armor","vis.arm","ab","ab","side","right");
K(a,"weapon","vis.wep","wep","w","pos","bottom");
h=a:toggle({name="weapon icon",flag="vis.wepicon",cb=T("wepIcon")}):dep(N);
h:color({flag="vis.wepiconcol",default=S,cb=x("wepIconCol")});
O=h:settings();
O:slider({name="size",flag="vis.wepiconsize",min=8,max=32,default=16,suffix="px",cb=T("wepIconSz")});
O:dropdown({name="side",flag="vis.wepiconpos",values=i,default="bottom",cb=T("wepIconPos")});
a:toggle({name="avatar",flag="vis.av",cb=T("av")}):dep(N);
K(B,"distance","vis.dis","dis","d","pos","bottom");
K(B,"money","vis.mon","mon","mon","pos","right");
K(B,"ping","vis.pn","pn","pn","pos","right");
local function h(K,o,Y)local O=o.."Col";
local T=o.."GrdCol";
local x=o.."Pos";
local p=o.."Grd";
if Y then
    G[o]=false;
end;
local A=B:toggle({name=K,flag="vis."..o,cb=function(M)t[o]=M;
G[o]=(if Y then
    not Y
else
    M)or false;
end
}):dep(N);
A:color({flag="vis."..o.."col",default=S,cb=function(Y)t[O][1],G[O][1]=Y,Y;
t[T][1],G[T][1]=Y,Y;
end
});
K=A:settings();
K:dropdown({name="side",flag="vis."..o.."pos",values=i,default="right",cb=function(i)t[x]=i;
G[x]=i;
end
});
K:toggle({name="gradient",flag="vis."..o.."grd",cb=function(K)t[p]=K;
G[p]=K;
end
}):color({flag="vis."..o.."col2",default=S,cb=function(K)t[T][2],G[T][2]=K,K;
end
});
end;
h("bomb","bomb",true);
h("scope","scope",true);
h("flashed","flashed");
h("defuse","defuse",true);
j.attach(b);
return b;
end;
D.H=function()local j,h,b,K=D.load("b"),D.load("q"),D.load("a"),D.load("j");
local S=h.world;
local o=j.lp;
local t=j.http;
local G=j.workspace;
local i=K.tp_model;
local Y=K.char_resolver;
local O=K.inventory;
local T,x=K.remotes,K.vm_flash;
local p=K.emit_fx;
local A=Enum.CameraMode.LockFirstPerson;
local M=Enum.CameraMode.Classic;
local a=Enum.CameraType.Custom;
local B=table.concat;
local N=math.max;
local I,R,n,E,d,w=type(i)=="table"and type(rawget(i,"ClearPlayerCache"))=="function",{},false,false,false;
local P={};
local function r(L)if type(L)~="string"then return nil;
elseif  L==""then return nil;
end;
local Z,X=pcall(t.JSONDecode,t,L);
if Z then
    if type(X)=="table"then return X;
end;
end;
return nil;
end;
local function t(L)if type(L)~="table"then return"";
end;
local Z={};
for X,q in L,nil,nil do
    local L=type(q)=="table"and q.Position or nil;
    if type(L)=="table"then Z[X]=tostring(q.Sticker).."@"..tostring(L.Rotation)..","..tostring(L.X)..","..tostring(L.Y);
else
    Z[X]=tostring(type(q)=="table"and q.Sticker or q);
end;
end;
return B(Z,";");
end;
local function L(Z)return B({tostring(Z.Identifier),tostring(Z.Name),tostring(Z.Skin),tostring(Z.Float),tostring(Z.StatTrack),tostring(Z.NameTag),t(Z.Stickers)},"|");
end;
local function t()local B={};
for Z=1,3,1 do
    local X=r(o:GetAttribute("Slot"..Z));
    if X then
        B[Z]=X;
    end;
end;
return B;
end;
local function B()local Z;
if type(Y)=="table"then if type(Y.getPlayerCharacter)=="function"then local X,q=pcall(Y.getPlayerCharacter,o);
Z=if X then
    if typeof(q)=="Instance"then q
else
    Z
else
    Z;
else
end;
else
end;
Z=Z or o.Character;
if Z then
    if Z.Parent then
        if Z:GetAttribute("Dead")~=true then
            return Z;
        end;
    end;
end;
return nil;
end;
local Y=j.plain;
local function Z(X,...)task.spawn(Y,X,...);
end;
local function X()if n then
    n=false;
    Y(i.ClearPlayerCache,o);
end;
table.clear(R);
end;
local function q(U)local z,J,y,f,k,g,Q=o:GetAttribute("CurrentEquipped"),o:GetAttribute("Slot1"),o:GetAttribute("Slot2"),o:GetAttribute("Slot3"),o:GetAttribute("Slot5"),o:GetAttribute("HasDefuseKit")==true or o:GetAttribute("HasRescueKit")==true,o:GetAttribute("Team");
local c=U==R.char and J==R.s1 and y==R.s2 and f==R.s3 and k==R.s5 and g==R.kit and Q==R.team;
if c then
    if z==R.raw then
        return;
    end;
end;
R.char=U;
R.raw=z;
R.s1=J;
R.s2=y;
R.s3=f;
R.s5=k;
R.kit=g;
R.team=Q;
f=r(z);
k,g=f and L(f)or nil,f~=nil and f.IsSuppressed==true;
if c then
    if n then
        if k==R.sig then
            if g==R.sup then
                return;
            end;
            R.sup=g;
            J,Q=Y(i.RefreshSuppressorState,o,f);
            if J then
                if Q then
                    return;
                end;
            end;
        end;
    end;
end;
R.sig=k;
R.sup=g;
R.name=f and f.Name or nil;
n=true;
if f then
    Z(i,o,f,t());
else
    Z(i.ClearPlayerCache,o);
    Z(i.RefreshObjectiveKitHolster,o);
    Z(i.RefreshBombHolster,o);
end;
end;
local function t(i)local Y,r=o.Character,G.CurrentCamera;
if Y then
    if r then
        if Y:GetAttribute("Dead")==true then
            return;
        elseif  o:GetAttribute("IsSpectating")==true then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
local G=r.CameraSubject;
if r.CameraType~=a then
    return;
elseif  typeof(G)~="Instance"then return;
elseif  not(G:IsDescendantOf(Y))then
    return;
end;
G=i and N(tonumber(S.third_dist)or 10,0.5)or 0.5;
if o.CameraMaxZoomDistance~=G then
    o.CameraMaxZoomDistance=G;
    o.CameraMinZoomDistance=G;
elseif  o.CameraMinZoomDistance~=G then
    o.CameraMaxZoomDistance=G;
    o.CameraMinZoomDistance=G;
end;
G=i and M or A;
if o.CameraMode~=G then
    o.CameraMode=G;
end;
end;
local function G()local i=type(O)=="table"and rawget(O,"peekCurrentEquippedForMovement")or nil;
if type(i)~="function"then return"MuzzlePart";
end;
local Y,O=pcall(i);
i=Y and type(O)=="table"and O.Properties or nil;
if type(i)=="table"then if i.ShootingOptions=="Dual"then return O.ShootingHand=="Left"and"MuzzlePartL"or"MuzzlePartR";
end;
end;
return"MuzzlePart";
end;
P.on=function()local i=n and S.third==true;
return i;
end;
P.name=function()if n then
    if S.third then
        return R.name;
    end;
end;
return nil;
end;
P.model=function()if n then
    if not(S.third)then
        return nil;
    end;
else
    return nil;
end;
local i=R.char;
local Y=i and(i:FindFirstChild("WeaponModel"));
i=Y and(Y:FindFirstChild("Equipped"));
if i then
    if i:IsA("Model")then
        return i;
    end;
end;
return nil;
end;
P.muzzle=function(i)local Y=P.model();
local O=Y and(Y:FindFirstChild("Interactables"));
if not(O)then
    return nil;
end;
Y=O:FindFirstChild(i or G());
if Y then
    if Y:IsA("BasePart")then
        return Y;
    end;
end;
Y=O:FindFirstChild("MuzzlePart");
if Y then
    if Y:IsA("BasePart")then
        return Y;
    end;
end;
return nil;
end;
P.step=function()local G=S.third==true;
local i=G~=d or G and S.third_dist~=w;
if i then
    local Y;
    Y,d=S.third_dist,G;
    w=Y;
    t(G);
end;
if not(I)then
    return;
end;
i=G and B()or nil;
if not i then
    if n then
        X();
    elseif  next(R)~=nil then
        X();
    end;
    return;
end;
q(i);
end;
h=K.weapon;
K=type(h)=="table"and b.shared.fields[h]or nil;
local G,i=K and K.shoot or(type(h)=="table"and rawget(h,"shoot")or nil),j.getups;
if type(x)=="function"and type(p)=="function"and type(G)=="function"and type(i)=="function"then K,j=pcall(i,G);
if K and type(j)=="table"then for h,Y in j,nil,nil do
    if Y==x then
        b.upvalue(G,h,function(j,h,...)if not(E)then
            if n then
                if S.third then
                    if typeof(j)=="Instance"then if type(h)=="string"then local S=P.muzzle(j.Name);
                    local Y=S and(S:FindFirstChild(h));
                    if Y then
                        pcall(p,Y);
                    end;
                end;
            end;
        end;
    end;
end;
return x(j,h,...);
end);
break;
end;
end;
end;
end;
i=type(T)=="table"and T.VFX or nil;
G=type(i)=="table"and i.CreateCharacterMuzzleFlash or nil;
if type(G)=="table"then if type(G.Listen)=="function"then K,T=pcall(G.Listen,function(j)if type(j)=="table"then if j.UserId==o.UserId then
    E=true;
end;
end;
end);
if K then
    if type(T)=="function"then b.adopt(T);
end;
end;
end;
end;
b.teardown(function()if I then
    X();
end;
if d then
    d=false;
    t(false);
end;
end);
return P;
end;
D.I=function()local j=D.load("b");
local h,b,K,S,o=D.load("q"),D.load("f"),D.load("a"),D.load("j"),D.load("H");
local t=h.world;
local G=h.misc;
local i=j.workspace;
local Y=j.host;
local O=S.local_char;
local T=S.weapon_props;
local S=b.trim;
local b=table.clear;
local x=Enum.Material.ForceField;
local p=Enum.HighlightDepthMode.Occluded;
local A,M=h.white,{forcefield=x};
M.neon=Enum.Material.Neon;
M.metal=Enum.Material.Metal;
M.chrome=Enum.Material.Glass;
local h,a,B,N={HumanoidRootPart=true,Camera=true,ViewmodelLight=true,MuzzlePart=true},{SurfaceGui=1,BillboardGui=1,Beam=1,Trail=1,Highlight=1,PointLight=1,SpotLight=1,SurfaceLight=1,Smoke=1,Fire=1,Sparkles=1,ParticleEmitter=2,Decal=3},{Shirt="ShirtTemplate",Pants="PantsTemplate"},{WeaponModel=true,WeaponAttachments=true};
local I=NumberSequence.new(1);
local R=j.weak();
local n=j.weak();
local E=j.weak();
local d=j.weak();
local w=j.weak();
local P=j.weak();
local r,L,Z,X,q=j.weak(),{},{},{};
local U,z,J=true,0,{};
local function y(f)local k=J[f];
if k then
    return k;
end;
k=nil;
if type(T)=="function"then local g,Q=pcall(T,f);
k=if g then
    if type(Q)=="table"then Q
else
    k
else
    k;
else
end;
if k then
else
    local T=j.module(j.storage,"Database","Custom","Weapons",f);
    k=if type(T)=="table"then T
else
    k;
end;
j.reclaim();
local j="other";
if k then
    local T,g,Q=k.Class,k.MuzzleType,k.Type;
    j=if T=="Melee"then"knife"else if T=="Grenade"then"grenades"else if T=="C4"then"bomb"else if T=="Weapon"then if g=="Sniper"then"snipers"else if g=="ShotGun"then"shotguns"else if g=="MachineGun"then"machine guns"else if Q=="Pistol"and g~="Zeus x27"then"pistols"else if Q=="Rifle"then"rifles"else if Q=="SMG"then"smgs"else j
else
    j;
else
end;
if k then
    J[f]=j;
end;
return j;
end;
local function j(T,J)local f=T.Name;
if f=="Left Arm"then return true;
elseif  f=="Right Arm"then return true;
elseif  f=="Glove"then return true;
elseif  f=="Sleeve"then return true;
end;
local k=T.Parent;
while k and k~=J do
    f=k.Name;
    if f=="Left Arm"then return true;
elseif  f=="Right Arm"then return true;
elseif  f=="Arms"then return true;
end;
k=k.Parent;
end;
return false;
end;
local function T(J,f)local k=J.Parent;
while k and k~=f do
    if N[k.Name]then
        if k.Parent==f then
            return true;
        end;
    end;
    k=k.Parent;
end;
return false;
end;
local function N()local J=i.CurrentCamera;
if J~=q then
    for i=#X,1,-1 do
        X[i]:Disconnect();
        X[i]=nil;
    end;
    q,U=J,true;
    if J then
        local function i()U=true;
    end;
    X[1]=J.ChildAdded:Connect(i);
    X[2]=J.ChildRemoved:Connect(i);
end;
end;
if U then
    U=false;
    local i=0;
    if J then
        local f=J:GetChildren();
        for J=1,#f,1 do
            local k=f[J];
            if k:IsA("Model")then
                i+=1;
                Z[i]=k;
            else
            end;
        end;
    else
    end;
    S(Z,i);
end;
return Z;
end;
local function i(J,f)local k,g=r[J];
if k then
    g=k;
else
    g={parts={},texs={},arms={},vis={},cloth={},dirty=true};
    r[J]=g;
    local function k()g.dirty=true;
end;
g.added=J.DescendantAdded:Connect(k);
g.gone=J.DescendantRemoving:Connect(k);
end;
if g.dirty then
    g.dirty=false;
    g.arm_tops=nil;
    g.tool_tops=nil;
    local k,Q,c,H,_=g.parts,g.texs,g.arms,g.vis,g.cloth;
    b(c);
    local b,s,F,v,u=J:GetDescendants(),0,0,0,0;
    for V=1,#b,1 do
        local e=b[V];
        if not(f)then
            if T(e,J)then
                continue;
            end;
        end;
        if e:IsA("BasePart")then
            V=e.Name;
            if f then
                if h[V]then
                else
                    s+=1;
                    k[s]=e;
                    c[e]=j(e,J);
                end;
            else
                if V~="HumanoidRootPart"then if V~="CameraPart"then local j=s+1;
                k[j]=e;
                s=j;
            else
            end;
        else
        end;
    end;
else
    if e:IsA("Texture")then
        F+=1;
        Q[F]=e;
    else
        if f then
            if a[e.ClassName]then
                v+=1;
                H[v]=e;
            else
            end;
        else
            if e.ClassName=="Decal"then v+=1;
            H[v]=e;
        else
            if B[e.ClassName]then
                u+=1;
                _[u]=e;
            else
            end;
        end;
    end;
end;
end;
end;
S(k,s);
S(Q,F);
S(H,v);
S(_,u);
end;
return g;
end;
local function j()for h,b in r,nil,nil do
    if not(h.Parent)then
        if b.added then
            b.added:Disconnect();
        end;
        if b.gone then
            b.gone:Disconnect();
        end;
        r[h]=nil;
    end;
end;
end;
local function h(b,T,J,f,k)local g,Q=J or x,R[b];
if Q then
else
    Q={mat=b.Material,col=b.Color,refl=b.Reflectance};
    if b:IsA("MeshPart")then
        Q.tex=b.TextureID;
    end;
    R[b]=Q;
    J=b:GetChildren();
    for c=1,#J,1 do
        local H=J[c];
        if H:IsA("SurfaceAppearance")then
            if n[H]==nil then
                n[H]=b;
                c=Q.sa;
                if c then
                else
                    c={};
                    Q.sa=c;
                end;
                c[#c+1]=H;
                H.Parent=nil;
            end;
        end;
    end;
end;
Q.gen=k;
if b.Material~=g then
    b.Material=g;
end;
if b.Color~=T then
    b.Color=T;
end;
if f then
    if b.Reflectance~=f then
        b.Reflectance=f;
    end;
    Q.lit=true;
elseif  Q.lit then
    Q.lit=nil;
    b.Reflectance=Q.refl;
end;
if Q.tex then
    if b.TextureID~=""then b.TextureID="";
end;
end;
end;
local function b(T,J,f,k,g)if not(k)then
    h(T,J,f,nil,g);
    return false;
end;
if T.Transparency<1 then
    if T.LocalTransparencyModifier<1 then
        h(T,J,f,1,g);
        return true;
    end;
end;
return false;
end;
local function h(T)local J=R[T];
if not(J)then
    return;
end;
R[T]=nil;
local f=T.Parent~=nil;
if f then
    T.Material=J.mat;
    T.Color=J.col;
    if J.lit then
        T.Reflectance=J.refl;
    end;
    if J.tex then
        T.TextureID=J.tex;
    end;
end;
local k=J.sa;
if k then
    for g=1,#k,1 do
        J=k[g];
        n[J]=nil;
        if f then
            J.Parent=T;
        end;
    end;
end;
end;
local function T(J,f)local k=E[J];
if k then
    k.gen=f;
else
    E[J]={t=J.Transparency,gen=f};
end;
if J.Transparency~=1 then
    J.Transparency=1;
end;
end;
local function J(f)local k=E[f];
if not(k)then
    return;
end;
E[f]=nil;
if f.Parent then
    f.Transparency=k.t;
end;
end;
local function f(k,g)local Q=d[k];
if Q then
    Q.gen=g;
else
    d[k]={t=k.Transparency,gen=g};
end;
if k.Transparency<1 then
    k.Transparency=1;
end;
end;
local function k(g)local Q=d[g];
if not(Q)then
    return;
end;
d[g]=nil;
if g.Parent then
    g.Transparency=Q.t;
end;
end;
local function g(Q,c)local H=a[Q.ClassName];
if not(H)then
    return;
end;
local a=w[Q];
if a then
    a.gen=c;
else
    a={k=H,gen=c};
    if H==3 then
        a.t=Q.Transparency;
    else
        a.e=Q.Enabled;
        if H==2 then
            a.t=Q.Transparency;
        end;
    end;
    w[Q]=a;
end;
if H==3 then
    if Q.Transparency<1 then
        Q.Transparency=1;
    end;
else
    if Q.Enabled then
        Q.Enabled=false;
    end;
    if H==2 then
        if Q.Transparency~=I then
            Q.Transparency=I;
        end;
    end;
end;
end;
local function a(I)local Q=w[I];
if not(Q)then
    return;
end;
w[I]=nil;
if not(I.Parent)then
    return;
end;
if Q.k==3 then
    I.Transparency=Q.t;
else
    if Q.k==2 then
        I.Transparency=Q.t;
    end;
    I.Enabled=Q.e;
end;
end;
local function I(Q,c)local H=P[Q];
local _=H and H.k or B[Q.ClassName];
local B=Q[_];
if H then
    if B~=""then H.t=B;
end;
else
    H={k=_,t=B};
    P[Q]=H;
end;
H.gen=c;
if B~=""then Q[_]="";
end;
end;
local function B(Q)local c=P[Q];
if not(c)then
    return;
end;
P[Q]=nil;
if Q.Parent then
    Q[c.k]=c.t;
end;
end;
local function Q(c,H,_)local s=_ and"arm_tops"or"tool_tops";
local F=c[s];
if F~=nil then
    return F;
end;
local v,u,V=c.parts,c.arms,{};
for e=1,#v,1 do
    local l=v[e];
    if u[l]~=_ then
        while l and l~=H and not V[l]do
            V[l]=true;
            l=l.Parent;
        end;
    end;
end;
local e,l={},0;
F={};
for C=1,#v,1 do
    local W=v[C];
    if u[W]==_ then
        local _,v=W.Parent,W;
        while _ and _~=H and not V[_]do
            v=if _:IsA("Model")then
                _
            else
                v;
                _=_.Parent;
            end;
            if e[v]then
            else
                e[v]=true;
                l+=1;
                C=F;
                if l>8 then
                    F=false;
                    break;
                end;
                C[l]=v;
            end;
        else
        end;
    end;
    c[s]=F;
    return F;
end;
local function c(H,_,s)local F=L[H];
if F then
else
    local v=Instance.new("Highlight");
    v.FillTransparency=1;
    v.OutlineTransparency=0.2;
    v.DepthMode=p;
    v.Adornee=H;
    v.Parent=Y;
    F={inst=v};
    L[H]=F;
end;
F.gen=s;
if F.col~=_ then
    F.col=_;
    F.inst.OutlineColor=_:Lerp(A,0.6);
end;
end;
local function Y()for p,A in L,nil,nil do
    L[p]=nil;
    pcall(A.inst.Destroy,A.inst);
end;
end;
local p={restore_all=function()for A in R,nil,nil do
    h(A);
end;
for A,H in n,nil,nil do
    n[A]=nil;
    if H then
        if H.Parent then
            A.Parent=H;
        end;
    end;
end;
end,show_all=function()for A in E,nil,nil do
    J(A);
end;
for A in d,nil,nil do
    k(A);
end;
for A in w,nil,nil do
    a(A);
end;
for A in P,nil,nil do
    B(A);
end;
end,drop_cache=function()for A,n in r,nil,nil do
    if n.added then
        n.added:Disconnect();
    end;
    if n.gone then
        n.gone:Disconnect();
    end;
    r[A]=nil;
end;
for A=#X,1,-1 do
    X[A]:Disconnect();
    X[A]=nil;
end;
S(Z,0);
q,U=nil,true;
end,sync=function()local S,A,n,r=t.body_chams,t.tool_chams,t.third,t.hand_chams;
if S then
elseif  A then
elseif  n then
elseif  r then
elseif  next(R)==nil then
    if next(E)==nil then
        if next(d)==nil then
            if next(w)==nil then
                if next(P)==nil then
                    if next(L)==nil then
                        return;
                    end;
                end;
            end;
        end;
    end;
end;
local Z=O and O.getCurrentCharacter()or nil;
local O,X=Z and not Z.IsDestroyed and Z.Character or nil,N();
z+=1;
Z=z;
if O and S then
    local N=i(O,false);
    local q,U,z=N.parts,t.body_chams_col,t.body_chams_mat;
    local H,_,s=M[z]or x,z=="chrome",false;
    for z=1,#q,1 do
        s=if b(q[z],U,H,_,Z)then
            true
        else
            s;
        end;
        if s then
            H,_,q=N.texs,N.vis,N.cloth;
            for N=1,#H,1 do
                f(H[N],Z);
            end;
            for N=1,#_,1 do
                g(_[N],Z);
            end;
            for N=1,#q,1 do
                I(q[N],Z);
            end;
            c(O,U,Z);
        end;
    end;
    S,O=t.hand_chams_mat,t.tool_chams_mat;
    local N,I,q,U,z,H,_=M[S]or x,M[O]or x,S=="chrome",O=="chrome",t.hand_chams_col,t.tool_chams_col,G.hands;
    S,O=_ or r and(q or N==x),t.tool_chams_kinds;
    for t=1,#X,1 do
        local G=X[t];
        t=i(G,true);
        local M,s,F,v,u=t.parts,t.texs,t.arms,t.vis,A and(O==nil or O[y(G.Name)]==true);
        local V,e,l=u and(U or I==x),false,false;
        for x=1,#M,1 do
            local C=M[x];
            x=F[C];
            if n or _ and x then
                T(C,Z);
            else
                if x then
                    e=if r then
                        if b(C,z,N,q,Z)then
                            true
                        else
                            e
                        else
                            e;
                        else
                            l=if u then
                                if b(C,H,I,U,Z)then
                                    true
                                else
                                    l
                                else
                                    l;
                                end;
                            end;
                        end;
                        if n then
                            for T=1,#s,1 do
                                f(s[T],Z);
                            end;
                            for T=1,#v,1 do
                                g(v[T],Z);
                            end;
                        elseif  e or l then
                            if S and V then
                                c(G,l and H or z,Z);
                            else
                                F=Q(t,G,e);
                                if F then
                                    M=e and z or H;
                                    for t=1,#F,1 do
                                        c(F[t],M,Z);
                                    end;
                                end;
                            end;
                        end;
                    end;
                    if n and A then
                        S=o.model();
                        if S and(O==nil or O[y(o.name()or"")]==true)then
                            z,X=i(S,true).parts,false;
                            for o=1,#z,1 do
                                X=if b(z[o],H,I,U,Z)then
                                    true
                                else
                                    X;
                                end;
                                if X then
                                    c(S,H,Z);
                                end;
                            end;
                        end;
                        for b,S in R,nil,nil do
                            if S.gen~=Z then
                                h(b);
                            end;
                        end;
                        for h,b in E,nil,nil do
                            if b.gen~=Z then
                                J(h);
                            end;
                        end;
                        for h,b in d,nil,nil do
                            if b.gen~=Z then
                                k(h);
                            end;
                        end;
                        for h,b in w,nil,nil do
                            if b.gen~=Z then
                                a(h);
                            end;
                        end;
                        for h,b in P,nil,nil do
                            if b.gen~=Z then
                                B(h);
                            end;
                        end;
                        for h,b in L,nil,nil do
                            if b.gen~=Z then
                                L[h]=nil;
                                b.inst:Destroy();
                            end;
                        end;
                        j();
                    end
                };
                p.unload=function()Y();
                p.restore_all();
                p.show_all();
                p.drop_cache();
            end;
            K.teardown(p.unload);
            return p;
        end;
        D.J=function()local j,h,b=D.load("b"),D.load("q"),D.load("a");
        local K,S=D.load("j"),h.world;
        local o=j.lighting;
        local t=j.workspace;
        local G=j.lp;
        local j=math.floor;
        local i=math.clamp;
        local Y=math.max;
        local O,T=math.abs,{};
        T.ambient=o.Ambient;
        T.outdoor=o.OutdoorAmbient;
        T.bright=o.Brightness;
        T.exposure=o.ExposureCompensation;
        T.clock=o.ClockTime;
        T.fog_col=o.FogColor;
        T.fog_start=o.FogStart;
        T.fog_end=o.FogEnd;
        T.shadows=o.GlobalShadows;
        local x;
        local p,A=true;
        local function M()if p then
            p=false;
            x=o:FindFirstChildOfClass("Atmosphere");
        end;
        if x then
            if not(x.Parent)then
                x=nil;
            end;
        end;
        local a=x;
        return a;
    end;
    local function x()p=true;
end;
b.connect(o.ChildAdded,x);
b.connect(o.ChildRemoved,x);
local function x()if A then
    return;
end;
local p=M();
if not(p)then
    return;
end;
A={density=p.Density,col=p.Color,offset=p.Offset};
end;
local function p()local a=M();
if a then
    if not(A)then
        return;
    end;
else
    return;
end;
a.Density=A.density;
a.Color=A.col;
a.Offset=A.offset;
end;
local A,a;
local function B()if A then
    if A.Parent then
        local N=A;
        return N;
    end;
    A:Destroy();
end;
A=Instance.new("ColorCorrectionEffect");
A.Parent=o;
local N=A;
return N;
end;
local function N()if a then
    if a.Parent then
        local I=a;
        return I;
    end;
    a:Destroy();
end;
a=Instance.new("BloomEffect");
a.Parent=o;
local I=a;
return I;
end;
local I,R,n,E,d={jungle={SkyboxBk="rbxassetid://214399891",SkyboxDn="rbxassetid://214399887",SkyboxFt="rbxassetid://214399894",SkyboxLf="rbxassetid://214405668",SkyboxRt="rbxassetid://214399899",SkyboxUp="rbxassetid://214399889"},blossom={SkyboxBk="rbxassetid://271042516",SkyboxDn="rbxassetid://271077243",SkyboxFt="rbxassetid://271042556",SkyboxLf="rbxassetid://271042310",SkyboxRt="rbxassetid://271042467",SkyboxUp="rbxassetid://271077958"},["red night"]={SkyboxBk="rbxassetid://401664839",SkyboxDn="rbxassetid://401664862",SkyboxFt="rbxassetid://401664960",SkyboxLf="rbxassetid://401664881",SkyboxRt="rbxassetid://401664901",SkyboxUp="rbxassetid://401664936"},purple={SkyboxBk="rbxassetid://13694952867",SkyboxDn="rbxassetid://13694968325",SkyboxFt="rbxassetid://13694980654",SkyboxLf="rbxassetid://13694998113",SkyboxRt="rbxassetid://13695002700",SkyboxUp="rbxassetid://13695007103"},foggy={SkyboxBk="rbxassetid://1370717244",SkyboxDn="rbxassetid://1370717336",SkyboxFt="rbxassetid://1370717438",SkyboxLf="rbxassetid://1370717567",SkyboxRt="rbxassetid://1370717698",SkyboxUp="rbxassetid://1370717782"},["grey sky"]={SkyboxBk="rbxassetid://92464172",SkyboxDn="rbxassetid://92464250",SkyboxFt="rbxassetid://92464217",SkyboxLf="rbxassetid://92464234",SkyboxRt="rbxassetid://92464189",SkyboxUp="rbxassetid://92464157"},["chill gray"]={SkyboxBk="rbxassetid://93835356175299",SkyboxDn="rbxassetid://124313541577723",SkyboxFt="rbxassetid://135070042914730",SkyboxLf="rbxassetid://93985108616528",SkyboxRt="rbxassetid://78988353701881",SkyboxUp="rbxassetid://111665514165992"},overcast={SkyboxBk="rbxassetid://104492444422288",SkyboxDn="rbxassetid://119285770695744",SkyboxFt="rbxassetid://103366247949453",SkyboxLf="rbxassetid://93011517808079",SkyboxRt="rbxassetid://127582448480235",SkyboxUp="rbxassetid://73127053819001"},["pink sky"]={SkyboxBk="rbxassetid://271042516",SkyboxDn="rbxassetid://271077243",SkyboxFt="rbxassetid://271042556",SkyboxLf="rbxassetid://271042310",SkyboxRt="rbxassetid://271042467",SkyboxUp="rbxassetid://271077958"},sunset={SkyboxBk="rbxassetid://458016711",SkyboxDn="rbxassetid://458016826",SkyboxFt="rbxassetid://458016532",SkyboxLf="rbxassetid://458016655",SkyboxRt="rbxassetid://458016782",SkyboxUp="rbxassetid://458016792"},night={SkyboxBk="rbxassetid://48020371",SkyboxDn="rbxassetid://48020144",SkyboxFt="rbxassetid://48020234",SkyboxLf="rbxassetid://48020211",SkyboxRt="rbxassetid://48020254",SkyboxUp="rbxassetid://48020383"},evening={SkyboxBk="rbxassetid://7950569153",SkyboxDn="rbxassetid://7950570785",SkyboxFt="rbxassetid://7950572449",SkyboxLf="rbxassetid://7950573918",SkyboxRt="rbxassetid://7950575055",SkyboxUp="rbxassetid://7950627627"},["cloudy skies"]={SkyboxBk="rbxassetid://151165214",SkyboxDn="rbxassetid://151165197",SkyboxFt="rbxassetid://151165224",SkyboxLf="rbxassetid://151165191",SkyboxRt="rbxassetid://151165206",SkyboxUp="rbxassetid://151165227"},["elegant morning"]={SkyboxBk="rbxassetid://153767241",SkyboxDn="rbxassetid://153767216",SkyboxFt="rbxassetid://153767266",SkyboxLf="rbxassetid://153767200",SkyboxRt="rbxassetid://153767231",SkyboxUp="rbxassetid://153767288"},["fade blue"]={SkyboxBk="rbxassetid://153695414",SkyboxDn="rbxassetid://153695352",SkyboxFt="rbxassetid://153695452",SkyboxLf="rbxassetid://153695320",SkyboxRt="rbxassetid://153695383",SkyboxUp="rbxassetid://153695471"},neptune={SkyboxBk="rbxassetid://218955819",SkyboxDn="rbxassetid://218953419",SkyboxFt="rbxassetid://218954524",SkyboxLf="rbxassetid://218958493",SkyboxRt="rbxassetid://218957134",SkyboxUp="rbxassetid://218950090"},["night sky"]={SkyboxBk="rbxassetid://12064107",SkyboxDn="rbxassetid://12064152",SkyboxFt="rbxassetid://12064121",SkyboxLf="rbxassetid://12063984",SkyboxRt="rbxassetid://12064115",SkyboxUp="rbxassetid://12064131"},["setting sun"]={SkyboxBk="rbxassetid://626460377",SkyboxDn="rbxassetid://626460216",SkyboxFt="rbxassetid://626460513",SkyboxLf="rbxassetid://626473032",SkyboxRt="rbxassetid://626458639",SkyboxUp="rbxassetid://626460625"},vaporwave={SkyboxBk="rbxassetid://1417494030",SkyboxDn="rbxassetid://1417494146",SkyboxFt="rbxassetid://1417494253",SkyboxLf="rbxassetid://1417494402",SkyboxRt="rbxassetid://1417494499",SkyboxUp="rbxassetid://1417494644"},["white sky"]={SkyboxBk="rbxassetid://153767241",SkyboxDn="rbxassetid://153767216",SkyboxFt="rbxassetid://153767266",SkyboxLf="rbxassetid://153767200",SkyboxRt="rbxassetid://153767231",SkyboxUp="rbxassetid://153767288"},["black sky"]={SkyboxBk="rbxassetid://48020371",SkyboxDn="rbxassetid://48020144",SkyboxFt="rbxassetid://48020234",SkyboxLf="rbxassetid://48020211",SkyboxRt="rbxassetid://48020254",SkyboxUp="rbxassetid://48020383"},["cyan sky"]={SkyboxBk="rbxassetid://153695414",SkyboxDn="rbxassetid://153695352",SkyboxFt="rbxassetid://153695452",SkyboxLf="rbxassetid://153695320",SkyboxRt="rbxassetid://153695383",SkyboxUp="rbxassetid://153695471"}},{galaxy=15983996673,anime=13107361022,minecraft=2758029221};
local function w()local kids=o:GetChildren();
for ii=1,#kids do
    local P=kids[ii];
    if P:IsA("Sky") and P~=n then
        if not E then
            E=P;
            d=o;
            P.Parent=nil;
        else
            P.Parent=nil;
            P:Destroy();
        end;
    end;
end;
end;
local function P(r)local L=I[r];
if L then
    w();
    if n then
        n:Destroy();
    end;
    local I=Instance.new("Sky");
    for Z,X in L,nil,nil do
        I[Z]=X;
    end;
    I.Parent=o;
    n=I;
    return;
end;
local I=R[r];
if not I then
    return;
end;
b.spawn(function()local R,r=pcall(game.GetObjects,game,"rbxassetid://"..I);
if R then
    if type(r)~="table"then return;
end;
else
    return;
end;
R=nil;
for I=1,#r,1 do
    local L=r[I];
    R=R or(if L:IsA("Sky")then
        L
    else
        (L:FindFirstChildWhichIsA("Sky",true)));
    end;
    for I=1,#r,1 do
        local L=r[I];
        if L~=R then
            if R then
                if not(R:IsDescendantOf(L))then
                    L:Destroy();
                end;
            else
                L:Destroy();
            end;
        end;
    end;
    if R then
        if b.alive()then
            if not(S.sky)then
                if R then
                    R:Destroy();
                end;
                return;
            end;
        else
            if R then
                R:Destroy();
            end;
            return;
        end;
    else
        if R then
            R:Destroy();
        end;
        return;
    end;
    w();
    if n then
        n:Destroy();
    end;
    R.Parent=o;
    n=R;
end);
end;
local function I()if n then
    n:Destroy();
    n=nil;
end;
if E then
    E.Parent=d or o;
    E,d=nil,nil;
end;
end;
local R,n,E,d;
local function w(r)r.Orientation=Enum.ParticleOrientation.FacingCamera;
r.Brightness=1;
end;
local function r(L)L.Brightness=2;
end;
local function L(Z)Z.Shape=Enum.ParticleEmitterShape.Box;
Z.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume;
end;
local function Z(X,q,U)local z=n;
if not(z)then
    return;
end;
E,d=nil,nil;
z.Texture=X=="stars"and"rbxasset://textures/particles/sparkles_main.dds"or"rbxasset://textures/particles/smoke_main.dds";
z.LightInfluence=0;
z.LightEmission=0.4;
z.ZOffset=0;
z.Drag=0;
z.EmissionDirection=Enum.NormalId.Bottom;
z.Rate=U;
z.Color=ColorSequence.new(q);
pcall(w,z);
if X=="stars"then z.LightEmission=0.15;
z.Rate=Y(10,U*0.4);
z.Lifetime=NumberRange.new(6,9);
z.Speed=NumberRange.new(4,8);
z.Acceleration=Vector3.new(1,-3,0.6);
z.SpreadAngle=Vector2.new(16,16);
z.Rotation=NumberRange.new(0,360);
z.RotSpeed=NumberRange.new(-14,14);
z.Squash=NumberSequence.new(0);
z.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0,0),NumberSequenceKeypoint.new(0.1,0.5,0.14),NumberSequenceKeypoint.new(0.5,0.62,0.16),NumberSequenceKeypoint.new(0.9,0.44,0.12),NumberSequenceKeypoint.new(1,0,0)});
z.Transparency=NumberSequence.new(0);
pcall(r,z);
elseif  X=="snow"then z.Lifetime=NumberRange.new(4,6);
z.Speed=NumberRange.new(6,12);
z.Acceleration=Vector3.new(2,-6,1);
z.SpreadAngle=Vector2.new(35,35);
z.Rotation=NumberRange.new(0,360);
z.RotSpeed=NumberRange.new(-40,40);
z.Squash=NumberSequence.new(0);
z.Size=NumberSequence.new(0.55);
z.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(0.8,0.3),NumberSequenceKeypoint.new(1,1)});
else
    z.Lifetime=NumberRange.new(5,7);
    z.Speed=NumberRange.new(5,10);
    z.Acceleration=Vector3.new(4,-5,2);
    z.SpreadAngle=Vector2.new(40,40);
    z.Rotation=NumberRange.new(0,360);
    z.RotSpeed=NumberRange.new(-80,80);
    z.Squash=NumberSequence.new(1.4);
    z.Size=NumberSequence.new(0.5);
    z.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.15),NumberSequenceKeypoint.new(0.85,0.25),NumberSequenceKeypoint.new(1,1)});
end;
end;
local function w()if R then
    R:Destroy();
end;
R,n,E,d=nil,nil,nil,nil;
end;
local function r()if R then
    if R.Parent then
        return;
    end;
end;
R=Instance.new("Part");
R.Anchored=true;
R.CanCollide=false;
R.CanQuery=false;
R.CanTouch=false;
R.Transparency=1;
local X=R;
X.Size=Vector3.new(260,140,260);
R.Parent=t;
n=Instance.new("ParticleEmitter");
pcall(L,n);
n.Parent=R;
Z(S.fx_type,S.fx_col,S.fx_rate);
X=n;
X:Emit(i(j(S.fx_rate*0.16),30,140));
end;
local L,X=K.data;
local function q()if not(L)then
    return nil;
end;
local U,z=pcall(L.Get,G,"Settings.Game.Viewmodel");
if U then
    if type(z)=="table"then return z;
end;
end;
return nil;
end;
local function G()if not(X)then
    return;
end;
local L=q();
if L then
    L["X Offset"]=X.x;
    L["Y Offset"]=X.y;
    L["Z Offset"]=X.z;
end;
X=nil;
end;
local function L()if not(S.hands)then
    G();
    return;
end;
local U=q();
if not(U)then
    return;
end;
X=X or{x=tonumber(U["X Offset"])or 0,y=tonumber(U["Y Offset"])or 0,z=tonumber(U["Z Offset"])or 0};
if U["X Offset"]~=S.hands_x then
    U["X Offset"]=S.hands_x;
end;
if U["Y Offset"]~=S.hands_y then
    U["Y Offset"]=S.hands_y;
end;
if U["Z Offset"]~=S.hands_z then
    U["Z Offset"]=S.hands_z;
end;
end;
h=K.camera;
if type(h)=="table"then if type(h.setPerspective)=="function"then b.field(h,"setPerspective",function(K)return function(X,q,U)if S.third then
    return K(false,q,S.third_dist);
end;
return K(X,q,U);
end;
end);
end;
end;
local K,X,q,U,z,J,skyHold;
h={sync=function()L();
if S.fullbright then
    if o.Ambient~=S.fb_col then
        o.Ambient=S.fb_col;
    end;
    if o.OutdoorAmbient~=S.fb_col then
        o.OutdoorAmbient=S.fb_col;
    end;
    local L=S.fb_power/100*Y(T.bright,1);
    if O(o.Brightness-L)>0.001 then
        o.Brightness=L;
    end;
elseif  S.ambient then
    if o.Ambient~=S.ambient_col then
        o.Ambient=S.ambient_col;
    end;
    if o.OutdoorAmbient~=S.ambient_col then
        o.OutdoorAmbient=S.ambient_col;
    end;
    if o.Brightness~=T.bright then
        o.Brightness=T.bright;
    end;
else
    if o.Ambient~=T.ambient then
        o.Ambient=T.ambient;
    end;
    if o.OutdoorAmbient~=T.outdoor then
        o.OutdoorAmbient=T.outdoor;
    end;
    if o.Brightness~=T.bright then
        o.Brightness=T.bright;
    end;
end;
if S.no_shadows then
    if o.GlobalShadows then
        o.GlobalShadows=false;
    end;
elseif  o.GlobalShadows~=T.shadows then
    o.GlobalShadows=T.shadows;
end;
if S.exposure then
    local L=S.exposure_val/100;
    if O(o.ExposureCompensation-L)>0.001 then
        o.ExposureCompensation=L;
    end;
elseif  o.ExposureCompensation~=T.exposure then
    o.ExposureCompensation=T.exposure;
end;
if S.time then
    if O(o.ClockTime-S.time_hour)>0.001 then
        o.ClockTime=S.time_hour;
    end;
elseif  O(o.ClockTime-T.clock)>0.001 then
    o.ClockTime=T.clock;
end;
if S.fog then
    x();
    local x=M();
    if x then
        local M=i(100/Y(S.fog_end,1),0,1);
        if O(x.Density-M)>0.001 then
            x.Density=M;
        end;
        if x.Color~=S.fog_col then
            x.Color=S.fog_col;
        end;
    end;
    if o.FogStart~=S.fog_start then
        o.FogStart=S.fog_start;
    end;
    if o.FogEnd~=S.fog_end then
        o.FogEnd=S.fog_end;
    end;
    if o.FogColor~=S.fog_col then
        o.FogColor=S.fog_col;
    end;
else
    p();
    if o.FogStart~=T.fog_start then
        o.FogStart=T.fog_start;
    end;
    if o.FogEnd~=T.fog_end then
        o.FogEnd=T.fog_end;
    end;
    if o.FogColor~=T.fog_col then
        o.FogColor=T.fog_col;
    end;
end;
if S.cc then
    local Y=B();
    Y.Enabled=true;
    local O,x,M=S.cc_sat/100,S.cc_bright/100,S.cc_contrast/100;
    if Y.Saturation~=O then
        Y.Saturation=O;
    end;
    if Y.Brightness~=x then
        Y.Brightness=x;
    end;
    if Y.Contrast~=M then
        Y.Contrast=M;
    end;
    if Y.TintColor~=S.cc_tint then
        Y.TintColor=S.cc_tint;
    end;
elseif  A then
    if A.Parent then
        A.Enabled=false;
    end;
end;
if S.bloom then
    local Y=N();
    Y.Enabled=true;
    local O,x=S.bloom_power/100,S.bloom_limit/100;
    if Y.Intensity~=O then
        Y.Intensity=O;
    end;
    if Y.Size~=S.bloom_size then
        Y.Size=S.bloom_size;
    end;
    if Y.Threshold~=x then
        Y.Threshold=x;
    end;
elseif  a then
    if a.Parent then
        a.Enabled=false;
    end;
end;
if S.sky then
    local bad=(not n) or n.Parent~=o;
    if not bad then
        local kids=o:GetChildren();
        for ii=1,#kids do
            local ch=kids[ii];
            if ch:IsA("Sky") and ch~=n then
                bad=true;
                break;
            end;
        end;
    end;
    if S.sky_preset~=X then
        bad=true;
    end;
    if bad then
        if (not skyHold) or S.sky_preset~=X then
            skyHold=true;
            K,X=true,S.sky_preset;
            P(S.sky_preset);
            task.delay(1.2,function() skyHold=false; end);
        end;
    end;
elseif K then
    K,X,skyHold=false,nil,false;
    I();
end;
if S.fx~=q then
    q=S.fx;
    if S.fx then
        r();
    else
        w();
    end;
end;
local K=S.fx and(S.fx_type~=U or S.fx_col~=z or S.fx_rate~=J);
if K then
    Z(S.fx_type,S.fx_col,S.fx_rate);
    if n then
        local K=n;
        K:Emit(i(j(S.fx_rate*0.16),30,140));
    end;
end;
local j,K,i=S.fx_type,S.fx_col,S.fx_rate;
U,z,J=j,K,i;
end,step_fx=function()if R then
    if not(R.Parent)then
        return;
    end;
else
    return;
end;
local j=t.CurrentCamera;
if not(j)then
    return;
end;
local K=j.CFrame;
local t,i=K.Position,K.LookVector;
j=Vector3.new(i.X,0,i.Z);
j=if j.Magnitude<0.05 then
    Vector3.new(0,0,-1)
else
    j.Unit;
    if E then
        if d then
            if(t-E).Magnitude<10 then
                if j:Dot(d)>0.95 then
                    return;
                end;
            end;
        end;
    end;
    E,d=t,j;
    i=R;
    i.CFrame=CFrame.new(t+j*57.2+Vector3.new(0,44,0));
end,unload=function()S.third=false;
S.body_chams=false;
S.body_chams_mat="forcefield";
S.tool_chams=false;
S.tool_chams_mat="forcefield";
S.hand_chams=false;
S.hand_chams_mat="forcefield";
S.tracers=false;
S.impacts=false;
S.hands=false;
S.xhair=false;
S.pen=false;
S.nade_path=false;
w();
I();
if A then
    A:Destroy();
    A=nil;
end;
if a then
    a:Destroy();
    a=nil;
end;
p();
G();
o.Ambient=T.ambient;
o.OutdoorAmbient=T.outdoor;
o.Brightness=T.bright;
o.ExposureCompensation=T.exposure;
o.ClockTime=T.clock;
o.FogColor=T.fog_col;
o.FogStart=T.fog_start;
o.FogEnd=T.fog_end;
o.GlobalShadows=T.shadows;
end
};
b.teardown(h.unload);
return h;
end;
D.K=function()local j,h,b,K=D.load("b"),D.load("q"),D.load("a"),D.load("j");
local S=h.world;
local o=h.misc;
local t=j.lp;
local G=j.workspace;
local i=K.inventory;
local Y=K.spectate;
local K=math.floor;
local O=math.min;
local T,x,p,A=math.max,{AWP=true,["SSG 08"]=true};
local M=j.screen(2147483647);
if not M then
    return{step=function()end
};
end;
M.Enabled=false;
b.own(M);
local j=Instance.new("Frame");
j.Size=UDim2.fromScale(1,1);
j.BackgroundTransparency=1;
j.BorderSizePixel=0;
j.Parent=M;
local a=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.06,0.957),NumberSequenceKeypoint.new(0.12,0.844),NumberSequenceKeypoint.new(0.18,0.684),NumberSequenceKeypoint.new(0.24,0.5),NumberSequenceKeypoint.new(0.3,0.316),NumberSequenceKeypoint.new(0.36,0.156),NumberSequenceKeypoint.new(0.42,0.043),NumberSequenceKeypoint.new(0.48,0),NumberSequenceKeypoint.new(1,0)});
local B=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.52,0),NumberSequenceKeypoint.new(0.58,0.043),NumberSequenceKeypoint.new(0.64,0.156),NumberSequenceKeypoint.new(0.7,0.316),NumberSequenceKeypoint.new(0.76,0.5),NumberSequenceKeypoint.new(0.82,0.684),NumberSequenceKeypoint.new(0.88,0.844),NumberSequenceKeypoint.new(0.94,0.957),NumberSequenceKeypoint.new(1,1)});
local function N(I,R)local n=Instance.new("Frame");
n.BackgroundTransparency=1;
n.BorderSizePixel=0;
n.Parent=j;
local j=Instance.new("Frame");
j.BorderSizePixel=0;
j.BackgroundColor3=S.xhair_col;
j.BackgroundTransparency=0;
j.ZIndex=3;
j.AnchorPoint=Vector2.new(0.5,0.5);
j.Position=UDim2.fromScale(0.5,0.5);
j.Size=I and UDim2.new(0,3,1,0)or UDim2.new(1,0,0,3);
j.Parent=n;
local E=Instance.new("UICorner");
E.CornerRadius=UDim.new(1,0);
E.Parent=j;
E=Instance.new("UIGradient");
E.Rotation=I and 90 or 0;
E.Transparency=R and B or a;
E.Parent=j;
return{holder=n,core=j};
end;
local j={};
m:rH(j,0,N(false,false),N(false,true),N(true,false),(N(true,true)));
j[1].holder.AnchorPoint=Vector2.new(1,0.5);
j[2].holder.AnchorPoint=Vector2.new(0,0.5);
j[3].holder.AnchorPoint=Vector2.new(0.5,1);
j[4].holder.AnchorPoint=Vector2.new(0.5,0);
local a,B,N,I;
local function R()if not(A and A.Parent and p and p.Parent)then
    local n=t:FindFirstChildOfClass("PlayerGui");
    p=n and n:FindFirstChild("MainGui");
    n=p and p:FindFirstChild("Gameplay");
    A=n and n:FindFirstChild("Middle");
    if not(A)then
        return false;
    end;
end;
local n=p.Enabled and A.Visible and A.Parent.Visible;
return n;
end;
local function n()local E=t.Character;
if E then
    if E:IsDescendantOf(G)then
        if E:GetAttribute("Dead")~=false then
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
local d=E:GetAttribute("Health");
return typeof(d)=="number"and d>0;
end;
local function E()local d=Y.GetCurrentSpectateInstance();
if not(d)then
    return nil;
end;
local Y,w=d.CurrentEquipped,d.Player;
return Y~=nil and x[Y.Name]==true and d.PerspectiveState=="First-Person"and w~=nil and(tonumber(w:GetAttribute("ScopeIncrement"))or 0)>0;
end;
local function Y()if S.xhair then
    if o.scope then
        if not(R())then
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
if t:GetAttribute("IsSpectating")==true then
    local o=E();
    if o~=nil then
        return o;
    end;
end;
if not(n())then
    return false;
end;
local o=i.peekCurrentEquippedForMovement();
local t=type(o)=="table"and o.Properties;
return type(t)=="table"and not o.IsDestroyed and o.IsEquipped==true and o.IsAiming==true and t.HasScope==true;
end;
h={step=function()local o,t=pcall(Y);
t=o and t==true;
if t~=I then
    M.Enabled=t;
    I=t;
end;
if not(t)then
    return;
end;
o=G.CurrentCamera;
if not o then
    return;
end;
local t=o.ViewportSize;
local o,G=T(24,K(O(t.X,t.Y)*0.36*S.xhair_size/100)),T(0,S.xhair_gap);
if o~=a or G~=B then
    j[1].holder.Position=UDim2.new(0.5,-G,0.5,0);
    j[1].holder.Size=UDim2.fromOffset(o,10);
    j[2].holder.Position=UDim2.new(0.5,G,0.5,0);
    j[2].holder.Size=UDim2.fromOffset(o,10);
    j[3].holder.Position=UDim2.new(0.5,0,0.5,-G);
    j[3].holder.Size=UDim2.fromOffset(10,o);
    j[4].holder.Position=UDim2.new(0.5,0,0.5,G);
    j[4].holder.Size=UDim2.fromOffset(10,o);
    a,B=o,G;
end;
t=S.xhair_col;
if t~=N then
    for K=1,4,1 do
        j[K].core.BackgroundColor3=t;
    end;
    N=t;
end;
end
};
b.teardown(function()p,A=nil,nil;
end);
return h;
end;
D.L=function()local j=D.load("b");
local h=D.load("a");
local b,K=D.load("j"),j.workspace;
local S=b.raycast;
local o=Enum.Material;
local t=o.Metal;
local G=table.clear;
local i,Y,O=math.max,{},{};
O[o.Cardboard]=10;
O[o.Fabric]=25;
O[o.Glass]=25;
O[o.Plastic]=10;
O[o.SmoothPlastic]=10;
O[o.Wood]=10;
O[o.WoodPlanks]=10;
local T,x,p={["Sandy Brick"]=0,IndoorWall=0},{Reactor=-1};
local function A()local M=K:FindFirstChild("Debris");
p=M and M:FindFirstChild("RaycastVisualizers")or nil;
return M;
end;
o=A();
if o then
    h.connect(o.ChildAdded,function(M)if M.Name=="RaycastVisualizers"then p=M;
end;
end);
h.connect(o.ChildRemoved,function(M)if M==p then
    p=nil;
end;
end);
else
    h.connect(K.ChildAdded,function(M)if M.Name=="Debris"then A();
end;
end);
end;
local A,M={ready=true},RaycastParams.new();
M.FilterType=Enum.RaycastFilterType.Exclude;
M.IgnoreWater=false;
M.CollisionGroup="Bullet";
local a=RaycastParams.new();
a.CollisionGroup="Bullet";
local B=RaycastParams.new();
B.FilterType=Enum.RaycastFilterType.Include;
B.CollisionGroup="Bullet";
local N,I,R={},{},{};
local n,E=j.weak(),{instance=nil,position=nil,normal=nil,material=nil};
local function d(w)local P=n[w];
if P~=nil then
    return P;
end;
P=w.Name=="CollisionCapsule"or w.Name=="HumanoidRootPart"or w:HasTag("CharacterAccessory")or w:FindFirstAncestorWhichIsA("Accessory")~=nil or p~=nil and w:IsDescendantOf(p);
n[w]=P;
return P;
end;
local function n(w)local P=w.Parent;
if P then
    if P:HasTag("BreakableDoor")then
        return t;
    end;
end;
return w.Material;
end;
local function t(w)if w~=0 then
    return w;
end;
local P=K:GetAttribute("Map");
if typeof(P)~="string"then return w;
end;
return x[P]or w;
end;
local function x(w,P,r,L)r=r or M;
r.FilterDescendantsInstances=L or Y;
local M=(K:Raycast(w,P,r));
while M do
    local L=M.Instance;
    if not(d(L))then
        E.instance=L;
        E.position=M.Position;
        E.normal=M.Normal;
        E.material=M.Material;
        return E;
    end;
    r:AddToFilter(L);
    M=(K:Raycast(w,P,r));
end;
E.instance=nil;
E.position=w+P;
E.normal=nil;
E.material=nil;
return E;
end;
local function M(w,P,r,L)local Z=x(w,P,r,L);
return{instance=Z.instance,position=Z.position,normal=Z.normal,material=Z.material};
end;
local function w(P,r,L,Z,X,q)a.FilterDescendantsInstances=Z or Y;
G(I);
G(R);
Z=r.Unit;
local Y,U,z,J,y=Z*1000,{},false,P,0;
for f=1,100,1 do
    if z then
        break;
    end;
    r=1000;
    if q then
        r=q+8-i((J-P):Dot(Z),0);
        if r<=0 then
            break;
        end;
    else
    end;
    f=K:Raycast(J,Z*r,a);
    if not f then
        break;
    end;
    local i=f.Instance;
    a:AddToFilter(i);
    if d(i)then
    else
        local a=f.Position;
        y+=1;
        U[y]={instance=i,position=a,normal=f.Normal,material=n(i)};
        local d=X~=nil and(i.Parent==X or i:IsDescendantOf(X));
        z=if d then
            true
        else
            if q then
                if(a-P):Dot(Z)>=q then
                    true
                else
                    z
                else
                    z;
                    N[1]=i;
                    B.FilterDescendantsInstances=N;
                    local i=a+Y;
                    local Y=K:Raycast(i,a-i,B);
                    if not(Y)then
                        break;
                    end;
                    local K,B=Y.Instance,(a-Y.Position).Magnitude;
                    i=K.MaterialVariant;
                    local P,r=i~=""and T[i]or nil;
                    if P~=nil then
                        if not(d)then
                            a=(R[i]or 0)+B;
                            R[i]=a;
                            if a>t(P)+L then
                                break;
                            end;
                        end;
                        r=(n(K));
                    else
                        local i=n(K);
                        if not(d)then
                            local T=(I[i]or 0)+B;
                            I[i]=T;
                            if T>t(O[i]or 0)+L then
                                break;
                            end;
                        end;
                        r=Y.Material;
                    end;
                    y+=1;
                    U[y]={instance=K,position=Y.Position,normal=Y.Normal,material=r};
                    J=Y.Position;
                end;
            end;
            return U;
        end;
        A.cast=M;
        A.probe=x;
        A.through=w;
        A.patch=function(K)if type(S)~="table"then return;
    elseif  type(K)~="function"then return;
end;
local t=j.getups;
if type(t)~="function"then return;
end;
local j,i=pcall(t,K);
if j then
    if type(i)~="table"then return;
end;
else
    return;
end;
for j,t in i,nil,nil do
    if t==S.cast then
        h.upvalue(K,j,M);
    elseif  t==S.castThrough then
        h.upvalue(K,j,w);
    end;
end;
end;
o=b.bullet;
if type(o)=="table"then A.patch(rawget(o,"_performRaycast"));
end;
h.teardown(function()G(N);
G(I);
G(R);
E.instance=nil;
E.position=nil;
E.normal=nil;
E.material=nil;
p=nil;
end);
return A;
end;
D.M=function()local j=D.load("b").lp;
return{origin=function(h)local b=h.ViewportSize;
local K,S=h:ViewportPointToRay(b.X*0.5,b.Y*0.5).Origin,j.Character;
if not(S)then
    return K,false;
end;
h=nil;
b=S:FindFirstChild("CameraPart");
if b and(b:IsA("BasePart"))then
    h=b.Position;
else
    local j=S:FindFirstChild("Head");
    if j and(j:IsA("BasePart"))then
        h=j.Position;
    else
        local j=S:FindFirstChild("HumanoidRootPart");
        h=if j then
            if j:IsA("BasePart")then
                j.Position+Vector3.new(0,1.6,0)
            else
                h
            else
                h;
            end;
        end;
        if not h then
            return K,false;
        end;
        if(h-K).Magnitude>1 then
            return h,true;
        end;
        return h,false;
    end
};
end;
D.N=function()local j,h,b,K,S,o=D.load("b"),D.load("q"),D.load("a"),D.load("j"),D.load("L"),D.load("M");
local t=h.world;
local G=h.white;
local h=j.workspace;
local j=S.cast;
local i=S.through;
local Y=K.ray_ignore;
local O=K.inventory;
local T=K.legit_ready;
local K=math.clamp;
local x=math.floor;
local p=math.abs;
local A=math.tan;
local M=math.rad;
local a=math.max;
local B=Instance.new("Part");
B.Anchored=true;
B.CanCollide=false;
B.CanQuery=false;
B.CanTouch=false;
B.CastShadow=false;
B.Massless=true;
B.Transparency=1;
B.Size=Vector3.new(0.01,0.01,0.001);
B.CFrame=CFrame.new(0,-100000,0);
B.Parent=h;
b.own(B);
local N=Instance.new("SurfaceGui");
N.Adornee=B;
N.AlwaysOnTop=true;
N.LightInfluence=0;
N.Face=Enum.NormalId.Front;
N.CanvasSize=Vector2.new(64,64);
N.Enabled=false;
N.Parent=B;
local I=Instance.new("Frame");
I.Size=UDim2.fromScale(1,1);
I.BackgroundColor3=t.pen_no;
I.BackgroundTransparency=0.58;
I.BorderSizePixel=0;
I.Parent=N;
local R=Instance.new("UIStroke");
R.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;
R.LineJoinMode=Enum.LineJoinMode.Miter;
R.Thickness=7;
R.Color=t.pen_no:Lerp(G,0.18);
R.Transparency=0.04;
R.Parent=I;
local n=RaycastParams.new();
n.FilterType=Enum.RaycastFilterType.Exclude;
n.IgnoreWater=false;
n.CollisionGroup="Bullet";
local E,d,w,P,r;
local L,Z,X,q=false,0;
local function U()E,d,w,P,r,L=nil,nil,nil,nil,nil,false;
if N.Enabled then
    N.Enabled=false;
end;
end;
local function z(J,y,f,k)local g=Y();
local Q=j(J,y*f,n,g);
if Q then
    if Q.instance then
        if typeof(Q.position)~="Vector3"then return Q,false;
    end;
else
    return Q,false;
end;
else
    return Q,false;
end;
f=i(J,y,k,g,nil,a((Q.position-J):Dot(y)-0.05,0));
y,J=f and f[1],f and f[2];
return Q,y~=nil and J~=nil and y.instance==Q.instance and J.instance==Q.instance;
end;
S={step=function()if not(t.pen)then
    if d then
        U();
    elseif  N.Enabled then
        U();
    end;
    return;
end;
if not(B.Parent)then
    return;
end;
local a=h.CurrentCamera;
if not(a)then
    U();
    return;
end;
local n=os.clock();
if n-Z>=0.033 then
    Z=n;
    local Z=O and O.peekCurrentEquippedForMovement();
    local O=Z and Z.Properties;
    if T and type(j)=="function"and type(i)=="function"and type(Y)=="function"and Z~=nil and not Z.IsDestroyed and Z.IsEquipped~=false then
        if O~=nil then
            if O.Class=="Weapon"then local j=a.ViewportSize;
            local i,Y,T=a:ViewportPointToRay(j.X*0.5,j.Y*0.5).Direction,tonumber(O.Range)or 500,tonumber(O.Penetration)or 0;
            if i.Magnitude<=0 then
                U();
            elseif  Y<=0 then
                U();
            else
                j=i.Unit;
                local i,O,Z=pcall(z,o.origin(a),j,Y,T);
                if if i then
                    not O
                else
                    not i then
                        U();
                    elseif  O.instance then
                        if typeof(O.position)~="Vector3"then U();
                    else
                        local o=typeof(O.normal)=="Vector3"and O.normal or-j;
                        o,E,P,r=o.Magnitude<=0 and-j or o.Unit,nil,nil,nil;
                        d,w=O.position,o;
                        L=Z==true;
                        if O.instance:IsA("BasePart")then
                            local j=O.instance.CFrame;
                            E=O.instance;
                            P=j:PointToObjectSpace(O.position);
                            r=j:VectorToObjectSpace(o);
                        end;
                    end;
                else
                    U();
                end;
            end;
        else
            U();
        end;
    else
        U();
    end;
else
    U();
end;
end;
if not(d)then
    return;
end;
local j,o=d,w;
if E then
    if not(E:IsDescendantOf(h))then
        U();
        return;
    end;
    n=E.CFrame;
    j,o=n:PointToWorldSpace(P),n:VectorToWorldSpace(r);
    if o.Magnitude<=0 then
        U();
        return;
    end;
    o=o.Unit;
else
end;
n=a.ViewportSize;
local h=a:ViewportPointToRay(n.X*0.5,n.Y*0.5);
local i=h.Direction;
if i.Magnitude>0 then
    i=i.Unit;
    local Y=o:Dot(i);
    if p(Y)>0.001 then
        local O=o:Dot(j-h.Origin)/Y;
        j=if O>0 then
            h.Origin+i*O
        else
            j;
        else
        end;
    else
    end;
    i=a.CFrame;
    h=(j-i.Position):Dot(i.LookVector);
    if h<=0 then
        N.Enabled=false;
        return;
    end;
    local Y=i.UpVector;
    Y-=o*Y:Dot(o);
    if Y.Magnitude<=0.001 then
        Y=i.RightVector;
        Y-=o*Y:Dot(o);
    else
    end;
    if Y.Magnitude<=0.001 then
        N.Enabled=false;
        return;
    end;
    Y=Y.Unit;
    local O,T,p=x(K(tonumber(t.pen_size)or 12,6,36)+0.5),math.max(n.Y,1),1+K((16-h)/16,0,1)*0.6;
    i=math.max(0.004,2*h*A(M(a.FieldOfView*0.5))*O*p/T);
    h=K(i*0.015,0.002,0.025);
    B.Size=Vector3.new(i,i,0.001);
    B.CFrame=CFrame.lookAt(j+o*h,j+o*(h+1),Y);
    T=L and t.pen_yes or t.pen_no;
    if T~=X then
        X=T;
        I.BackgroundColor3=T;
        R.Color=T:Lerp(G,0.18);
    end;
    if O~=q then
        q=O;
        R.Thickness=K(64/O,3,16);
    end;
    if not(N.Enabled)then
        N.Enabled=true;
    end;
end
};
b.teardown(U);
return S;
end;
D.O=function()local j=bit32.bxor;
local h=bit32.band;
local b=bit32.rshift;
local K=math.floor;
local S=math.ceil;
local o=math.min;
local t,G=math.clamp,{};
for i=0,255,1 do
    local Y=i;
    for O=1,8,1 do
        Y=if Y%2==1 then
            j(3988292384,b(Y,1))
        else
            b(Y,1);
        end;
        G[i]=Y;
    end;
    local function i(Y,O,T)local x=4294967295;
    for p=O,O+T-1,1 do
        x=j(G[h(j(x,buffer.readu8(Y,p)),255)],b(x,8));
    end;
    return j(x,4294967295);
end;
local function j(G,Y,O)buffer.writeu8(G,Y,h(b(O,24),255));
buffer.writeu8(G,Y+1,h(b(O,16),255));
buffer.writeu8(G,Y+2,h(b(O,8),255));
buffer.writeu8(G,Y+3,h(O,255));
end;
local G={137,80,78,71,13,10,26,10};
local Y={mask=function(O,T,x)if not(buffer)then
    return nil;
end;
local p=T*(1+O*4);
local A,M,a=buffer.create(p),1,0;
local function B(N)M=(M+N)%65521;
a=(a+M)%65521;
end;
local N=0;
for I=0,T-1,1 do
    local R=(I+0.5)/T;
    buffer.writeu8(A,N,0);
    B(0);
    N+=1;
    for n=0,O-1,1 do
        I=K(t(x(math.abs((n+0.5)/O*2-1),R),0,1)*255+0.5);
        buffer.writeu8(A,N,255);
        buffer.writeu8(A,N+1,255);
        buffer.writeu8(A,N+2,255);
        buffer.writeu8(A,N+3,I);
        B(255);
        B(255);
        B(255);
        B(I);
        N+=4;
    end;
end;
x=2+math.max(1,S(p/65535))*5+p+4;
local K,S=buffer.create(45+x+12),0;
for t=1,#G,1 do
    buffer.writeu8(K,S,G[t]);
    S+=1;
end;
j(K,S,13);
S+=4;
buffer.writestring(K,S,"IHDR");
B=S;
S=B+4;
j(K,S,O);
S+=4;
j(K,S,T);
S+=4;
buffer.writeu8(K,S,8);
S+=1;
buffer.writeu8(K,S,6);
S+=1;
buffer.writeu8(K,S,0);
S+=1;
buffer.writeu8(K,S,0);
S+=1;
buffer.writeu8(K,S,0);
S+=1;
j(K,S,i(K,B,17));
S+=4;
j(K,S,x);
S+=4;
buffer.writestring(K,S,"IDAT");
T=S;
S=T+4;
buffer.writeu8(K,S,120);
S+=1;
buffer.writeu8(K,S,1);
B=p;
S+=1;
O=0;
while B>0 do
    p=o(65535,B);
    buffer.writeu8(K,S,B-p==0 and 1 or 0);
    S+=1;
    buffer.writeu8(K,S,h(p,255));
    S+=1;
    buffer.writeu8(K,S,h(b(p,8),255));
    S+=1;
    local o=h(bit32.bnot(p),65535);
    buffer.writeu8(K,S,h(o,255));
    S+=1;
    buffer.writeu8(K,S,h(b(o,8),255));
    S+=1;
    buffer.copy(K,S,A,O,p);
    S+=p;
    O+=p;
    B=B-p;
end;
j(K,S,a*65536+M);
S+=4;
j(K,S,i(K,T,4+x));
S+=4;
j(K,S,0);
S+=4;
buffer.writestring(K,S,"IEND");
j(K,S+4,i(K,S,4));
return buffer.tostring(K);
end
};
return Y;
end;
D.P=function()local j=D.load("b");
local h,b=D.load("q"),D.load("f");
local K=D.load("a");
local S=D.load("j");
local o,t=D.load("O"),D.load("H");
local G=h.world;
local i=j.workspace;
local Y=j.tween;
local O=j.debris;
local T,x=j.custom_asset,math.clamp;
local p=math.max;
local A=math.min;
local M=math.abs;
local a=math.exp;
local B=math.tan;
local N=math.rad;
local I,I,R=math.floor,Color3.new(1,1,1),true;
local function n(E)return x(tonumber(E)or 0,0,1);
end;
local function E(d)d=n(d);
return d*d*(3-2*d);
end;
local function d(w,P)local r=E(A(P,1-P)/0.18);
local E,L=0.004+r^2.6*0.996,r^1.25;
r,P=w/(0.26*E),w/(0.8*E);
E=n(L*a(-(r*r)*2.66))*0.98;
return E+n(L*a(-(P*P)*2.66))*0.4*(1-E);
end;
local a;
h=K.shared;
local E,w=h.beam_uri,false;
if type(isfile)=="function"then local P,r=pcall(isfile,"bs_beam_profile_v2.png");
w=P and r==true;
else
end;
local P;
if type(E)=="string"and#E>0 and w then
    P=E;
else
    if type(writefile)=="function"then if type(T)=="function"then if buffer then
        local w=o.mask(128,512,d);
        if w then
            if pcall(writefile,"bs_beam_profile_v2.png",w)then
                local w,r=pcall(T,"bs_beam_profile_v2.png");
                if w then
                    if type(r)=="string"then if#r>0 then
                        h.beam_uri=r;
                        a=r;
                    else
                    end;
                else
                end;
            else
            end;
        else
        end;
    else
    end;
else
end;
else
end;
else
end;
P=a;
end;
local h,T={},{0,0.02,0.05,0.09,0.13,0.18,0.5,0.82,0.87,0.91,0.95,0.98,1};
for a=1,#T,1 do
    h[a]={T[a],1-d(0,T[a])};
end;
local function a(w)if P then
    return NumberSequence.new(n(w));
end;
local r,L={},1-n(w);
for Z=1,#h,1 do
    w=h[Z];
    r[Z]=NumberSequenceKeypoint.new(w[1],n(1-(1-w[2])*L));
end;
return NumberSequence.new(r);
end;
local h=Instance.new("Part");
h.Anchored=true;
h.CanCollide=false;
h.CanQuery=false;
h.CanTouch=false;
h.CastShadow=false;
h.Transparency=1;
h.Size=Vector3.one;
h.CFrame=CFrame.new();
h.Parent=i.CurrentCamera or i;
K.own(h);
K.connect(i:GetPropertyChangedSignal("CurrentCamera"),function()if not(R)then
    return;
end;
local n=i.CurrentCamera;
if n then
    if h.Parent~=n then
        h.Parent=n;
    end;
end;
end);
local n,w,r={},{},0;
local function L()local Z=Instance.new("Attachment");
Z.Parent=h;
local X=Instance.new("Attachment");
X.Parent=h;
local q=Instance.new("Beam");
q.Attachment0=Z;
q.Attachment1=X;
q.FaceCamera=true;
q.TextureMode=Enum.TextureMode.Stretch;
q.TextureSpeed=0;
q.TextureLength=1;
q.LightEmission=0;
q.LightInfluence=0;
q.Segments=2;
q.CurveSize0=0;
q.CurveSize1=0;
q.ZOffset=0;
q.Width0=0;
q.Width1=0;
q.Color=ColorSequence.new(I);
q.Transparency=NumberSequence.new(1);
q.Enabled=false;
if P then
    q.Texture=P;
end;
q.Parent=h;
local h=Instance.new("NumberValue");
h.Value=1;
h.Parent=q;
local P={beam=q,first=Z,second=X,driver=h,conn=h:GetPropertyChangedSignal("Value"):Connect(function()q.Transparency=a(h.Value);
end)};
r+=1;
return P;
end;
local function h(P)local Z=P.tween;
if not(Z)then
    return;
end;
P.tween=nil;
pcall(Z.Cancel,Z);
end;
local function P(Z)h(Z);
Z.beam.Enabled=false;
end;
local function Z(X)h(X);
if X.conn then
    X.conn:Disconnect();
    X.conn=nil;
end;
pcall(X.beam.Destroy,X.beam);
pcall(X.first.Destroy,X.first);
pcall(X.second.Destroy,X.second);
end;
local function X(q)P(q);
n[#n+1]=q;
end;
local function P()local q=table.remove(n);
if q then
    return q;
end;
if r<96 then
    return L();
end;
q=table.remove(w,1);
if q then
    h(q);
end;
return q;
end;
local function h(r,L,q)local U=r.ViewportSize;
if U.Y<=0 then
    return 0;
end;
return L*(2*q*B(N(r.FieldOfView)*0.5))/U.Y;
end;
local function B(N,r)if R then
    if N.tween~=r then
        return;
    end;
else
    return;
end;
for r=#w,1,-1 do
    if w[r]==N then
        b.drop(w,r);
        break;
    end;
end;
X(N);
end;
local function N(r,L,q,U,z)if R then
    if typeof(r)~="Vector3"then return;
elseif  typeof(L)~="Vector3"then return;
end;
else
    return;
end;
if(L-r).Magnitude<0.05 then
    return;
end;
local J=i.CurrentCamera;
if not(J)then
    return;
end;
local y=P();
if not(y)then
    return;
end;
local P=tonumber(U)or 5;
P=x(if P<=0.25 then
    P*100
else
    P,1,20)*1.25;
    local f,k,g=x(tonumber(z)or 1.2,0.05,10),(typeof(q)=="Color3"and q or I):Lerp(I,0.15),J.CFrame;
    U,z=p(-g:PointToObjectSpace(r).Z,0.25),p(-g:PointToObjectSpace(L).Z,0.25);
    q,g=h(J,P,U),h(J,P,z);
    if q<=0 then
        X(y);
        return;
    elseif  g<=0 then
        X(y);
        return;
    end;
    U=A(0.08,f*0.2);
    local h,A,I=p(f-U,0.01),y.beam,y.driver;
    y.first.Position=r;
    y.second.Position=L;
    A.Color=ColorSequence.new(k);
    A.Width0=q;
    A.Width1=g;
    I.Value=0;
    A.Transparency=a(0);
    A.Enabled=true;
    k=Y:Create(I,TweenInfo.new(h,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,0,false,U),{Value=1});
    y.tween=k;
    w[#w+1]=y;
    k:Play();
    task.delay(f+0.02,B,y,k);
end;
local h={};
local function Y(p,A,a)local B=Instance.new("Part");
B.Size=Vector3.new(0.05,0.05,0.05);
B.CFrame=CFrame.new(p);
B.Anchored=true;
B.CanCollide=false;
B.CanQuery=false;
B.CanTouch=false;
B.CastShadow=false;
B.Transparency=1;
B.Parent=i:FindFirstChild("Debris")or i;
p=Instance.new("BoxHandleAdornment");
p.Adornee=B;
p.Size=Vector3.new(0.35,0.35,0.35);
p.CFrame=CFrame.new();
p.AlwaysOnTop=true;
p.ZIndex=10;
p.Color3=A;
p.Transparency=0;
p.Visible=true;
p.Parent=B;
local i,A=#h+1,{part=B,box=p};
A.born,A.life,h[i]=os.clock(),a,A;
O:AddItem(B,a+0.5);
end;
local i=b.queue.new(16);
local function O(p)while true do
    local A=i:peek();
    if A then
        if p-A.time<=0.75 then
            break;
        end;
    else
        break;
    end;
    i:shift();
end;
while i:count()>64 do
    i:shift();
end;
end;
local function p(A,a)O((os.clock()));
local B=i.items;
for I=i.head,i.tail,1 do
    local P=B[I].packet;
    if type(P)=="table"then if type(P.Distance)=="number"then if typeof(P.Direction)=="Vector3"then if M(P.Distance-A)<=0.001 then
        if(P.Direction-a).Magnitude<=1.0E-5 then
            i:remove(I);
            return P;
        end;
    end;
end;
end;
end;
end;
return nil;
end;
local A={};
local function a(B,I)local P=1;
A[1]=B;
B=I.Hits;
if type(B)=="table"then for r=1,#B,1 do
    local L=B[r];
    if L then
        if typeof(L.Position)=="Vector3"then r=P+1;
        A[r]=L.Position;
        P=r;
    else
    end;
else
end;
end;
else
end;
if P==1 then
    if typeof(I.Origin)~="Vector3"then return;
elseif  typeof(I.Direction)~="Vector3"then return;
elseif  type(I.Distance)~="number"then return;
elseif  I.Distance<=0 then
    return;
end;
A[2]=I.Origin+I.Direction*I.Distance;
P=2;
else
end;
b.trim(A,P);
for B=1,P-1,1 do
    N(A[B],A[B+1],G.tracers_col,G.tracers_width,G.tracers_life);
end;
end;
local B={impacts=function(N)if G.impacts then
    if type(N)~="table"then return;
end;
else
    return;
end;
local I=N.Hits;
if type(I)~="table"then return;
end;
N=x(tonumber(G.impacts_life)or 3,1,30);
for x=1,#I,1 do
    local P=I[x];
    x=P and P.Position;
    if typeof(x)=="Vector3"then Y(x,G.impacts_col,N);
end;
end;
end,step=function()local Y=#h;
if Y==0 then
    return;
end;
local x=os.clock();
for N=Y,1,-1 do
    local Y=h[N];
    local I=Y.part;
    if I.Parent then
        local P=(x-Y.born)/Y.life;
        if P>=1 then
            b.drop(h,N);
            I:Destroy();
        else
            Y.box.Transparency=P;
        end;
    else
        b.drop(h,N);
    end;
end;
end
};
local function Y(x,N)local I=x.Hits;
if type(I)~="table"then return nil,nil;
end;
local P;
for r=#I,1,-1 do
    local L=I[r];
    if L and typeof(L.Position)=="Vector3"then P=L.Position;
    break;
end;
end;
P=P or(if typeof(x.Origin)=="Vector3"then if typeof(x.Direction)=="Vector3"then if type(x.Distance)=="number"then if x.Distance>0 then
    x.Origin+x.Direction*x.Distance
else
    P
else
    P
else
    P
else
    P);
    if not(P)then
        return nil,nil;
    end;
    I=P-N;
    N=I.Magnitude;
    if N<0.05 then
        return nil,nil;
    end;
    return N,I/N;
end;
local x;
do
    local N=S.tracer_fx;
    if type(N)=="function"then local function I(P,r,L,...)if t.on()then
        local X=t.muzzle();
        r=if X then
            X.Position
        else
            r;
        else
        end;
        if typeof(P)=="number"then if P>0 then
            if typeof(r)=="Vector3"then if typeof(L)=="Vector3"then if M(L.Magnitude-1)<=0.02 then
                local M=p(P,L);
                if M then
                    if G.tracers then
                        pcall(a,r,M);
                    end;
                    local p,a=Y(M,r);
                    if p then
                        if a then
                            return N(p,r,a,...);
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
return N(P,r,L,...);
end;
T=S.weapon;
E=type(T)=="table"and rawget(T,"shoot")or nil;
if type(E)=="function"and type(j.getups)=="function"then o,d=pcall(j.getups,E);
if o and type(d)=="table"then for o,Y in d,nil,nil do
    if Y==N then
        if K.upvalue(E,o,I)then
            x=E;
        else
        end;
        break;
    end;
end;
else
end;
else
end;
else
end;
end;
B.attach=function(o)local Y=S.bullet;
if type(Y)~="table"then return;
elseif  type(Y.create)~="function"then return;
end;
K.field(Y,"create",function(S)return function(Y,T,p)local M=S(Y,T,p);
if x and(G.tracers or t.on())then
    O(os.clock());
    if type(M)=="table"then if typeof(M.Origin)=="Vector3"then if typeof(M.Direction)=="Vector3"then if type(M.Distance)=="number"then if M.Distance>0 then
        i:push({packet=M,time=os.clock()});
    end;
end;
end;
end;
end;
end;
if G.impacts then
    j.elevate(B.impacts,M);
end;
if o then
    j.elevate(o,Y,M);
end;
return M;
end;
end);
end;
B.unload=function()R=false;
G.tracers=false;
G.impacts=false;
for j=#h,1,-1 do
    local S=h[j];
    h[j]=nil;
    if S.part.Parent then
        pcall(S.part.Destroy,S.part);
    end;
end;
for j=#w,1,-1 do
    Z(w[j]);
    w[j]=nil;
end;
for j=#n,1,-1 do
    Z(n[j]);
    n[j]=nil;
end;
i:reset();
b.trim(A,0);
end;
K.teardown(B.unload);
return B;
end;
D.Q=function()local j,h,b=D.load("b"),D.load("q"),D.load("a");
local K=j.assets;
local S=math.clamp;
local o=math.min;
local t=math.max;
local G=math.floor;
local i=math.ceil;
local Y=math.abs;
local O=string.sub;
local T=Color3.new(1,1,1);
local x=Color3.new();
local p,A=Vector2.zero,{alive=true,available=false,resolution=256,owners={}};
local M=j.screen(2147479999);
A.gui=M;
A.available=M~=nil;
local j=Enum.ImageCombineType.Overwrite;
local a,B=A.owners,{};
local function N(I)local R=a[I];
if R then
else
    R={open=false,ready=false,failed=false,expect=false,fill_used=0,fills={},stroke_used=0,strokes={},point_used=0,points={}};
    a[I]=R;
    B[#B+1]=I;
end;
return R;
end;
local function I(R)if not(R)then
    return;
end;
local n=R.banks;
for E=1,#n,1 do
    R=n[E];
    if R then
        if R.label then
            pcall(R.label.Destroy,R.label);
        end;
        if R.image then
            pcall(R.image.Destroy,R.image);
        end;
    end;
end;
end;
local function R(n)if not(n)then
    return;
end;
local E=n.banks;
for d=1,#E,1 do
    n=E[d];
    if n then
        d=n.groups;
        for n=1,#d,1 do
            local E=d[n];
            if E then
                pcall(E.Destroy,E);
            end;
        end;
    end;
end;
end;
local function n(E)if not(E)then
    return;
end;
local d=E.banks;
for w=1,#d,1 do
    E=d[w];
    if E then
        w=E.frames;
        for E=1,#w,1 do
            local d=w[E];
            if d then
                pcall(d.Destroy,d);
            end;
        end;
    end;
end;
end;
local E;
local function d()local w,P=E,Vector2.new(A.resolution,A.resolution);
for r=1,2,1 do
    local L=K:CreateEditableImage({Size=P});
    if not(L)then
        error("image");
    end;
    local K={image=L};
    w.banks[r]=K;
    r=Instance.new("ImageLabel");
    K.label=r;
    r.BackgroundTransparency=1;
    r.BorderSizePixel=0;
    r.ImageColor3=T;
    r.ImageTransparency=0.72;
    r.ScaleType=Enum.ScaleType.Stretch;
    r.Visible=false;
    r.ZIndex=1;
    r.ImageContent=Content.fromObject(L);
    r.Parent=M;
end;
end;
local function K()local w=E;
for P=1,2,1 do
    local r={groups={},paths={}};
    w.banks[P]=r;
    for w=1,3,1 do
        P=Instance.new("CanvasGroup");
        r.groups[w]=P;
        P.BackgroundTransparency=1;
        P.BorderSizePixel=0;
        P.Position=UDim2.fromOffset(0,0);
        P.Size=UDim2.fromScale(1,1);
        P.GroupTransparency=1;
        P.Visible=false;
        P.ZIndex=w+2;
        P.Parent=M;
        local L=Instance.new("Path2D");
        r.paths[w]=L;
        L.Visible=false;
        L.ZIndex=w+2;
        L.Parent=P;
    end;
end;
end;
local function w()local P=E;
for r=1,2,1 do
    local L={frames={}};
    P.banks[r]=L;
    for P=1,3,1 do
        r=Instance.new("Frame");
        L.frames[P]=r;
        r.AnchorPoint=Vector2.new(0.5,0.5);
        r.BackgroundTransparency=1;
        r.BorderSizePixel=0;
        r.Visible=false;
        r.ZIndex=P+11;
        r.Parent=M;
        P=Instance.new("UICorner");
        P.CornerRadius=UDim.new(1,0);
        P.Parent=r;
    end;
end;
end;
local function P(r,L)if A.alive then
    if not(A.available)then
        return nil;
    end;
else
    return nil;
end;
local Z={banks={},active=0};
E=Z;
local X=pcall(r);
E=nil;
if not(X)then
    L(Z);
    return nil;
end;
return Z;
end;
local function E(r)return typeof(r)=="Vector2"and r.X==r.X and r.Y==r.Y and Y(r.X)<100000000 and Y(r.Y)<100000000;
end;
local function r(L,Z,X,q)if type(X)~="table"then return false;
end;
local U,z,J,y,f=typeof(q)=="Vector2"and q or p,o(L.X,Z.X),o(L.Y,Z.Y),t(L.X,Z.X),t(L.Y,Z.Y);
for Z=1,#X,1 do
    q=X[Z];
    if typeof(q)=="Instance"then if q.Parent then
        if q.Visible then
            L,Z=q.AbsolutePosition+U,q.AbsoluteSize;
            if Z.X>0 then
                if Z.Y>0 then
                    if z<L.X+Z.X then
                        if y>L.X then
                            if J<L.Y+Z.Y then
                                if f>L.Y then
                                    return true;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
return false;
end;
local L,Z,X={},{},{};
local function q(U,z)local J=0;
for y=1,#U,1 do
    local f=U[y];
    if E(f)then
        y=J>0 and L[J]or nil;
        if y then
            if(f-y).Magnitude>0.2 then
                local y=J+1;
                L[y]=f;
                J=y;
            else
            end;
        else
            local y=J+1;
            L[y]=f;
            J=y;
        end;
    else
    end;
end;
J=if z then
    if J>2 then
        if(L[1]-L[J]).Magnitude<=0.2 then
            J-1
        else
            J
        else
            J
        else
            J;
            if J<=96 then
                return L,J;
            end;
            U=z and J or J-1;
            X[1]=0;
            for y=1,U,1 do
                local f=y==J and 1 or y+1;
                X[y+1]=X[y]+(L[f]-L[y]).Magnitude;
            end;
            local y=X[U+1];
            if y<=0.2 then
                return L,0;
            end;
            local f=1;
            for k=1,96,1 do
                local g=y*(z and(k-1)/96 or(k-1)/95);
                while f<U and X[f+1]<g do
                    f+=1;
                end;
                local U,z=f==J and 1 or f+1,X[f+1]-X[f];
                local J=z>0 and(g-X[f])/z or 0;
                Z[k]=L[f]:Lerp(L[U],S(J,0,1));
            end;
            return Z,96;
        end;
        local L={};
        local function Z(X,U,z)for J=1,U,1 do
            local y,f,k=X[J];
            if z then
                local z,g=X[J==1 and U or J-1],X[J==U and 1 or J+1];
                local Q,c=(g-z)/6,o((y-z).Magnitude,(g-y).Magnitude)*0.42;
                Q=if Q.Magnitude>c then
                    if Q.Magnitude>0 then
                        Q.Unit*c
                    else
                        Q
                    else
                        Q;
                        f,k=-Q,Q;
                    else
                        if J==1 and U>1 then
                            f,k=p,(X[2]-y)/3;
                        else
                            if J==U and U>1 then
                                f,k=(X[U-1]-y)/3,p;
                            else
                                if U>2 then
                                    local z,g=X[J-1],X[J+1];
                                    local X,Q=(g-z)/6,o((y-z).Magnitude,(g-y).Magnitude)*0.42;
                                    X=if X.Magnitude>Q then
                                        if X.Magnitude>0 then
                                            X.Unit*Q
                                        else
                                            X
                                        else
                                            X;
                                            f,k=-X,X;
                                        else
                                            f,k=p,p;
                                        end;
                                    end;
                                end;
                            end;
                            L[J]=Path2DControlPoint.new(UDim2.fromOffset(y.X,y.Y),UDim2.fromOffset(f.X,f.Y),UDim2.fromOffset(k.X,k.Y));
                        end;
                        for X=#L,U+1,-1 do
                            L[X]=nil;
                        end;
                        return L;
                    end;
                    local function X(U)if U then
                        if not(U.label)then
                            return true;
                        end;
                    else
                        return true;
                    end;
                    U.label.Visible=false;
                    return true;
                end;
                local function U(z)if not(z)then
                    return true;
                end;
                local J=z.banks;
                for z=1,#J,1 do
                    X(J[z]);
                end;
                return true;
            end;
            local function z(J)if not(J)then
                return true;
            end;
            local y,f=J.groups,J.paths;
            for k=1,#y,1 do
                J=f[k];
                if J then
                    J.Visible=false;
                end;
                local J=y[k];
                if J then
                    J.Visible=false;
                end;
            end;
            return true;
        end;
        local function J(y)if not(y)then
            return true;
        end;
        local f=y.banks;
        for y=1,#f,1 do
            z(f[y]);
        end;
        return true;
    end;
    local function y(f)if not(f)then
        return true;
    end;
    local k=f.frames;
    for g=1,#k,1 do
        f=k[g];
        if f then
            f.Visible=false;
        end;
    end;
    return true;
end;
local function f(k)if not(k)then
    return true;
end;
local g=k.banks;
for k=1,#g,1 do
    y(g[k]);
end;
return true;
end;
local function k(g)if g then
    if not(g.label)then
        return false;
    end;
else
    return false;
end;
g.label.Visible=true;
return true;
end;
local function g(Q)local c=Q and Q.groups;
if c then
    if#c<3 then
        return false;
    end;
else
    return false;
end;
for Q=1,3,1 do
    c[Q].Visible=true;
end;
return true;
end;
local function Q(c)local H=c and c.frames;
if H then
    if#H<3 then
        return false;
    end;
else
    return false;
end;
for c=1,3,1 do
    H[c].Visible=true;
end;
return true;
end;
local function c(H,_)if not(H)then
    return;
end;
local s=H.pending;
H.pending=nil;
if type(s)=="number"then if s>0 then
    if s~=H.active then
        _(H.banks[s]);
    end;
end;
end;
end;
local function H(_)local s,F,v=_.fills,_.strokes,_.points;
for u=1,#s,1 do
    c(s[u],X);
end;
for s=1,#F,1 do
    c(F[s],z);
end;
for s=1,#v,1 do
    c(v[s],y);
end;
_.ready=false;
end;
local function c(_,s,F)local v=_.pending;
if v==nil then
    return;
end;
if v==0 then
    F(_);
    _.active=0;
else
    local F,u=_.banks[v],_.banks[_.active];
    if u then
        if u~=F then
            s(u);
        end;
    end;
    _.active=v;
end;
_.pending=nil;
end;
local function _(s)local F,v,u,V=s.fills,s.strokes,s.points,true;
for e=1,#F,1 do
    local l=F[e];
    e=l.pending;
    if type(e)=="number"and e>0 and not k(l.banks[e])then
        V=false;
        break;
    end;
end;
if V then
    for k=1,#v,1 do
        local e=v[k];
        k=e.pending;
        if type(k)=="number"and k>0 and not g(e.banks[k])then
            V=false;
            break;
        end;
    end;
else
end;
if V then
    for k=1,#u,1 do
        local g=u[k];
        k=g.pending;
        if type(k)=="number"and k>0 and not Q(g.banks[k])then
            V=false;
            break;
        end;
    end;
    if not(V)then
        H(s);
        return false;
    end;
else
    H(s);
    return false;
end;
for k=1,#F,1 do
    c(F[k],X,U);
end;
for k=1,#v,1 do
    c(v[k],z,J);
end;
for k=1,#u,1 do
    c(u[k],y,f);
end;
s.ready=false;
return true;
end;
local k={};
local function g()local Q,c,s,F,v,u,V,e=k.bank,k.style,k.color,k.closed,k.width,k.opacity,k.base,k.controls;
local l,C=Q.groups,Q.paths;
for W=1,3,1 do
    local mF,DF,jF;
    if c=="trail"then mF,DF=W==1 and 5.4 or W==2 and 2.7 or 1.25,W==1 and 0.26 or W==2 and 0.72 or 1;
    Q=W==1 and 0.12 or W==2 and 0.42;
    jF=Q or 0.78;
else
    if c=="wave"then mF,DF=W==1 and 5 or W==2 and 2.45 or 0.95,W==1 and 0.22 or W==2 and 0.62 or 1;
    local Q=W==1 and 0.08 or W==2 and 0.34;
    jF=Q or 0.68;
else
    mF,DF=W==1 and 4.8 or W==2 and 2.35 or 1,W==1 and 0.14 or W==2 and 0.46 or 0.94;
    local Q=W==1 and 0 or W==2 and 0.22;
    jF=Q or 0.58;
end;
end;
local Q,c,hF=V+W,l[W],C[W];
c.ZIndex=Q;
c.GroupTransparency=1-u*DF;
hF.ZIndex=Q;
hF.Color3=s:Lerp(T,jF);
hF.Thickness=v*mF;
hF.Closed=F;
hF:SetControlPoints(e);
hF.Visible=true;
end;
end;
local function Q(c,s,F,v,u,V,e,l)if c then
    if F<(v and 3 or 2)then
        return false;
    end;
else
    return false;
end;
local C=c.active~=0 and c.active or 1;
local W=c.banks and c.banks[C];
if not(W)then
    return false;
end;
if C~=c.active then
    z(W);
end;
k.bank=W;
k.style=e;
k.color=u;
k.closed=v;
k.width=t(0.65,tonumber(V)or 1.5);
k.opacity=S(tonumber(l)or 1,0,1);
k.base=e=="trail"and 8 or e=="wave"and 5 or 2;
k.controls=Z(s,F,v);
if not(pcall(g))then
    if C~=c.active then
        z(W);
    end;
    return false;
end;
c.pending=C;
return true;
end;
local function Z(z,k,g,c,s,F,v,u)local V=N(z);
z=V.stroke_used+1;
V.stroke_used=z;
local e=V.strokes[z];
if e then
else
    e=P(K,R);
    if not(e)then
        V.failed=true;
        return false;
    end;
    V.strokes[z]=e;
end;
z=Q(e,k,g,c,s,F,v,u);
if not z then
    V.failed=true;
end;
return z;
end;
local K={};
local function z(k,g,Q,c,s,F,v,u,V)local e,l=q(g,Q);
if l<(Q and 3 or 2)then
    return true;
end;
if type(F)~="table"then return Z(k,e,l,Q,c,s,u,V);
elseif #F==0 then
    return Z(k,e,l,Q,c,s,u,V);
end;
local C,W=0;
if not(Q)then
    W=C;
    for mF=1,l-1,1 do
        local DF,jF=e[mF],e[mF+1];
        if r(DF,jF,F,v)then
            if W>=2 then
                Z(k,K,W,false,c,s,u,V);
            end;
            W=0;
        else
            if W==0 then
                g=W+1;
                K[g]=DF;
                W=g;
            else
                if(DF-K[W]).Magnitude>0.1 then
                    mF=W+1;
                    K[mF]=DF;
                    W=mF;
                else
                end;
            end;
            if(jF-K[W]).Magnitude>0.1 then
                W+=1;
                K[W]=jF;
            else
            end;
        end;
    end;
    if W>=2 then
        Z(k,K,W,false,c,s,u,V);
    end;
    return true;
end;
Q=nil;
for mF=1,l,1 do
    g=mF==l and 1 or mF+1;
    if r(e[mF],e[g],F,v)then
        Q=mF;
        break;
    end;
end;
if not Q then
    return Z(k,e,l,true,c,s,u,V);
end;
W=C;
for mF=1,l,1 do
    g=(Q+mF-1)%l+1;
    mF,C=g==l and 1 or g+1,e[g];
    local g=e[mF];
    if r(C,g,F,v)then
        if W>=2 then
            Z(k,K,W,false,c,s,u,V);
        end;
        W=0;
    else
        if W==0 then
            mF=W+1;
            K[mF]=C;
            W=mF;
        else
            if(C-K[W]).Magnitude>0.1 then
                local Q=W+1;
                K[Q]=C;
                W=Q;
            else
            end;
        end;
        if(g-K[W]).Magnitude>0.1 then
            W+=1;
            K[W]=g;
        else
        end;
    end;
end;
if W>=2 then
    Z(k,K,W,false,c,s,u,V);
end;
return true;
end;
local K={};
local function Z()local k,g,Q,c,s=K.bank,K.at,K.color,K.core,K.opacity;
local F=k.frames;
for k=1,3,1 do
    local v,u,V=k==1 and 3.4 or k==2 and 1.9 or 1,k==1 and 0.13 or k==2 and 0.52 or 1,k==1 and 0.08 or k==2 and 0.36 or 0.78;
    local e,l=c*2*v,F[k];
    l.Position=UDim2.fromOffset(g.X,g.Y);
    l.Size=UDim2.fromOffset(e,e);
    l.BackgroundColor3=Q:Lerp(T,V);
    l.BackgroundTransparency=1-s*u;
end;
end;
local function k(g,Q,c,s,F,v,u)if E(Q)then
    if typeof(c)~="Color3"then return false;
end;
else
    return false;
end;
local V=S(tonumber(u)or 1,0,1);
if V<=0 then
    return true;
elseif  r(Q,Q,F,v)then
    return true;
end;
v=N(g);
g=v.point_used+1;
v.point_used=g;
u=v.points[g];
if u then
else
    u=P(w,n);
    if not u then
        v.failed=true;
        return false;
    end;
    v.points[g]=u;
end;
F=u.active==1 and 2 or 1;
g=u.banks and u.banks[F];
if not g then
    v.failed=true;
    return false;
end;
y(g);
K.bank=g;
K.at=Q;
K.color=c;
K.core=t(1,tonumber(s)or 3);
K.opacity=V;
if not(pcall(Z))then
    y(g);
    v.failed=true;
    return false;
end;
u.pending=F;
return true;
end;
local K,w={begin=function(r)if not(A.alive)then
    return false;
end;
local Z=N(r);
if Z.ready then
    _(Z);
else
    H(Z);
end;
Z.open=true;
Z.failed=false;
Z.expect=false;
Z.fill_used=0;
Z.stroke_used=0;
Z.point_used=0;
return A.available;
end,expectFill=function(r)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
N(r).expect=true;
return true;
end,stroke=function(r,Z,y,g,Q,c,s,F,v)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
if type(Z)~="table"then return false;
elseif  typeof(g)~="Color3"then return false;
end;
return z(r,Z,y==true,g,Q,c,s,F,v);
end,point=function(r,Z,y,g,Q,c,s)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
return k(r,Z,y,g,Q,c,s);
end,trail=function(r,Z,y,g,Q,c,s)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
if type(Z)~="table"then return false;
elseif #Z<2 then
    return false;
elseif  typeof(y)~="Color3"then return false;
end;
local F,v,u=z(r,Z,false,y,g,Q,c,"trail",s),q(Z,false);
if u>0 then
    k(r,v[u],y,t(2.5,(tonumber(g)or 2)*1.45),Q,c,s);
end;
return F;
end
},{};
K.pulse=function(r,Z,q,y,k,g,Q,c,s)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
if E(Z)then
    if type(q)~="table"then return false;
elseif #q<3 then
    return false;
elseif  typeof(k)~="Color3"then return false;
end;
else
    return false;
end;
local F=S(tonumber(y)or 0,0,1);
if F<=0.01 then
    return true;
end;
y=#q;
for v=1,y,1 do
    w[v]=Z:Lerp(q[v],F);
end;
for Z=#w,y+1,-1 do
    w[Z]=nil;
end;
return z(r,w,true,k,g,Q,c,"wave",s);
end;
local w=table.create(32);
K.circle=function(r,Z,q,y,k,g,Q,c)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
if E(Z)then
    if typeof(y)~="Color3"then return false;
end;
else
    return false;
end;
local s=t(0,tonumber(q)or 0);
if s<=0.2 then
    return true;
end;
for F=1,32,1 do
    q=6.283185307179586*(F-1)/32;
    w[F]=Z+Vector2.new(math.cos(q),math.sin(q))*s;
end;
return z(r,w,true,y,k,g,Q,"wave",c);
end;
local w,r,Z,q={},{},{},{};
local z=Vector2.new(A.resolution,A.resolution);
local function y(k,g,Q,c,s,F)if g==0 then
    return 0;
end;
local v=k[g];
local u=Q and v.X or v.Y;
local V=s and u>=c or(if s then
    not s
else
    u<=c);
    local e=0;
    for l=1,g,1 do
        local g=k[l];
        l=Q and g.X or g.Y;
        local k=s and l>=c or(if s then
            not s
        else
            l<=c);
            if k~=V then
                local Q=l-u;
                local s=Q~=0 and(c-u)/Q or 0;
                e+=1;
                F[e]=v+(g-v)*S(s,0,1);
            else
            end;
            if k then
                e+=1;
                F[e]=g;
            else
            end;
            V,u,v=k,l,g;
        end;
        return e;
    end;
    local function k(g,Q,c,s,F,v)w[1]=g;
    w[2]=Q;
    w[3]=c;
    return y(r,y(w,y(r,y(w,3,true,0,true,r),true,s,false,w),false,0,true,r),false,F,false,v);
end;
local w={};
local function r()local y,g,Q,c,s,F,v,u=w.image,w.color,w.left,w.top,w.width,w.height,w.scale,w.used;
y:DrawRectangle(p,z,x,1,j);
for z=1,u,1 do
    local V,e=Z[z],q[z];
    z=V[1];
    local l=Vector2.new((z.X-Q)/s*v,(z.Y-c)/F*v);
    for C=2,e-1,1 do
        local e,W=V[C],V[C+1];
        z,C=Vector2.new((e.X-Q)/s*v,(e.Y-c)/F*v),Vector2.new((W.X-Q)/s*v,(W.Y-c)/F*v);
        if Y((z.X-l.X)*(C.Y-l.Y)-(z.Y-l.Y)*(C.X-l.X))>0.001 then
            y:DrawTriangle(l,z,C,g,0,j);
            y:DrawLine(l,z,g,0,j);
            y:DrawLine(z,C,g,0,j);
            y:DrawLine(C,l,g,0,j);
        end;
    end;
end;
u=w.masks;
if type(u)~="table"then return;
end;
local Y,z,V,e=w.resolution,w.right,w.bottom,typeof(w.inset)=="Vector2"and w.inset or p;
for p=1,#u,1 do
    g=u[p];
    if typeof(g)=="Instance"then if g.Parent then
        if g.Visible then
            local p,u=g.AbsolutePosition+e,g.AbsoluteSize;
            local g,e,l,C=t(Q,p.X),t(c,p.Y),o(z,p.X+u.X),o(V,p.Y+u.Y);
            if l>g then
                if C>e then
                    local p,z,u,V=S(G((g-Q)/s*v)-1,0,Y),S(G((e-c)/F*v)-1,0,Y),S(i((l-Q)/s*v)+1,0,Y),S(i((C-c)/F*v)+1,0,Y);
                    if u>p then
                        if V>z then
                            y:DrawRectangle(Vector2.new(p,z),Vector2.new(u-p,V-z),x,1,j);
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
end;
K.draw=function(j,S,Y,x,p,z,y)if A.alive then
    if not(A.available)then
        return false;
    end;
else
    return false;
end;
if E(S)then
    if type(Y)~="table"then return false;
elseif #Y<3 then
    return false;
end;
else
    return false;
end;
if typeof(x)~="Color3"then return false;
elseif  typeof(y)~="Vector2"then return false;
elseif  y.X<=1 then
    return false;
elseif  y.Y<=1 then
    return false;
end;
local g,Q,c,s,F,v,u,V=y.X,y.Y,math.huge,math.huge,-math.huge,-math.huge,#Y,0;
for e=1,u,1 do
    local l,C=Y[e],Y[e==u and 1 or e+1];
    if E(l)then
        if E(C)then
            y=Z[V+1];
            if y then
            else
                y={};
                Z[V+1]=y;
            end;
            e=k(S,l,C,g,Q,y);
            if e>=3 then
                local E=V+1;
                q[E]=e;
                local k,l,C,W=c,s,F,v;
                for mF=1,e,1 do
                    local e=y[mF];
                    k,l,C=o(k,e.X),o(l,e.Y),t(C,e.X);
                    W=t(W,e.Y);
                end;
                V,c,s,F,v=E,k,l,C,W;
            else
            end;
        else
        end;
    else
    end;
end;
if V==0 then
    return true;
end;
S,u,y,Y=t(0,G(c)-2),t(0,G(s)-2),o(g,i(F)+2),o(Q,i(v)+2);
g,Q=y-S,Y-u;
if g<=0 then
    return true;
elseif  Q<=0 then
    return true;
end;
local o=N(j);
j=o.fill_used+1;
o.fill_used=j;
local t=o.fills[j];
if t then
else
    t=P(d,I);
    if not(t)then
        return false;
    end;
    o.fills[j]=t;
end;
j=t.active~=0 and t.active or 1;
local G,i=j==1 and 2 or 1,t.banks and t.banks[j];
j=t.banks and t.banks[G];
if i then
    if i.image then
        if i.label then
            if j then
                if j.image then
                    if not(j.label)then
                        return false;
                    end;
                else
                    return false;
                end;
            else
                return false;
            end;
        else
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
j.label.Visible=false;
o=A.resolution;
w.image=j.image;
w.color=x;
w.masks=p;
w.inset=z;
w.left=S;
w.top=u;
w.right=y;
w.bottom=Y;
w.width=g;
w.height=Q;
w.resolution=o;
w.scale=o-1;
w.used=V;
if not(pcall(r))then
    X(j);
    return false;
end;
x=j.label;
x.Position=UDim2.fromOffset(S,u);
x.Size=UDim2.fromOffset(g,Q);
x.ImageColor3=T;
x.ImageTransparency=0.72;
x.Visible=true;
if i~=j then
    X(i);
end;
t.active=G;
t.pending=nil;
t.misses=0;
return true;
end;
K.finish=function(j)local S=a[j];
if S then
    if not(S.open)then
        return;
    end;
else
    return;
end;
S.open=false;
if S.failed then
    H(S);
    S.failed=false;
    return;
end;
local o,t,G=S.fills,S.strokes,S.points;
if j=="prediction"and S.expect and S.fill_used==0 then
    local i=o[1];
    if i then
        if i.active~=0 then
            i.misses=(i.misses or 0)+1;
            if i.misses>=3 then
                i.pending=0;
            else
                i.pending=nil;
            end;
        end;
    end;
    for i=2,#o,1 do
        o[i].pending=0;
    end;
else
    for i=S.fill_used+1,#o,1 do
        o[i].pending=0;
    end;
end;
o=O(j,1,10)=="prediction";
for i=1,S.stroke_used,1 do
    local Y=t[i];
    if Y then
        Y.missed=0;
    end;
end;
for i=S.stroke_used+1,#t,1 do
    local Y=t[i];
    if o then
        if Y.active~=0 then
            Y.missed=(Y.missed or 0)+1;
            if Y.missed>=2 then
                Y.pending=0;
            else
                Y.pending=nil;
            end;
        else
            Y.pending=0;
        end;
    else
        Y.pending=0;
    end;
end;
for o=S.point_used+1,#G,1 do
    G[o].pending=0;
end;
S.ready=true;
if j~="prediction"then _(S);
end;
end;
K.clear=function(j)local S=a[j];
if not(S)then
    return;
end;
S.open=false;
S.ready=false;
S.failed=false;
S.expect=false;
S.fill_used=0;
S.stroke_used=0;
S.point_used=0;
local o,t,G=S.fills,S.strokes,S.points;
for i=1,#o,1 do
    j=o[i];
    j.pending=nil;
    j.active=0;
    U(j);
end;
for j=1,#t,1 do
    S=t[j];
    S.pending=nil;
    S.active=0;
    J(S);
end;
for j=1,#G,1 do
    t=G[j];
    t.pending=nil;
    t.active=0;
    f(t);
end;
end;
local j,S=A.available and Instance.new("BindableFunction")or nil,{};
local function o()local t=S.fn;
if not(t)then
    return false;
end;
return t(S[1],S[2],S[3],S[4],S[5],S[6],S[7],S[8],S[9]);
end;
local function t()S.fn=nil;
S[1]=nil;
S[2]=nil;
S[3]=nil;
S[4]=nil;
S[5]=nil;
S[6]=nil;
S[7]=nil;
S[8]=nil;
S[9]=nil;
end;
local function G(i)i.OnInvoke=nil;
pcall(i.Destroy,i);
end;
K.destroy=function()if not(A.alive)then
    return;
end;
A.alive=false;
A.available=false;
for i=1,#B,1 do
    local Y=a[B[i]];
    if Y then
        local O,T,x=Y.fills,Y.strokes,Y.points;
        for Y=1,#O,1 do
            I(O[Y]);
        end;
        for Y=1,#T,1 do
            R(T[Y]);
        end;
        for Y=1,#x,1 do
            n(x[Y]);
        end;
        table.clear(O);
        table.clear(T);
        table.clear(x);
    end;
    B[i]=nil;
end;
table.clear(a);
table.clear(Z);
table.clear(q);
table.clear(L);
t();
if A.gui then
    pcall(A.gui.Destroy,A.gui);
    A.gui=nil;
end;
local i=j;
j=nil;
if i then
    task.defer(G,i);
end;
end;
if not j then
    local function G()return false;
end;
A.begin=G;
A.expectFill=G;
A.stroke=G;
A.point=G;
A.trail=G;
A.pulse=G;
A.circle=G;
A.draw=G;
A.finish=G;
A.clear=G;
A.destroy=K.destroy;
b.teardown(K.destroy);
h.world.zonefill=A;
return A;
end;
j.OnInvoke=o;
local o=j.Invoke;
local function G(i,Y,O,T,x,p,a,B,N,I)S.fn=i;
S[1]=Y;
S[2]=O;
S[3]=T;
S[4]=x;
S[5]=p;
S[6]=a;
S[7]=B;
S[8]=N;
S[9]=I;
a,B=pcall(o,j);
t();
if not a then
    A.last_error=tostring(B);
    return false;
end;
A.last_error=nil;
return B;
end;
local function S(o)return function(t,i,Y,O,T,x,p,a,B)if not(A.alive)then
    return false;
end;
return G(o,t,i,Y,O,T,x,p,a,B);
end;
end;
A.begin=S(K.begin);
A.expectFill=S(K.expectFill);
A.stroke=S(K.stroke);
A.point=S(K.point);
A.trail=S(K.trail);
A.pulse=S(K.pulse);
A.circle=S(K.circle);
A.draw=S(K.draw);
A.finish=S(K.finish);
A.clear=S(K.clear);
A.destroy=function()if not(A.alive)then
    return;
end;
if j then
    G(K.destroy);
else
    K.destroy();
end;
end;
b.own(M);
b.teardown(A.destroy);
h.world.zonefill=A;
return A;
end;
D.R=function()local j=D.load("b");
local h,b=D.load("q"),D.load("a");
local K,S,o=D.load("j"),D.load("f"),h.world;
local t=j.workspace;
local G=j.guiservice;
local i=j.input;
local Y=j.lp;
local O=h.white;
local h=math.clamp;
local T=math.min;
local x=math.max;
local p=math.abs;
local A=math.floor;
local M=math.ceil;
local a,B=math.sqrt,3.141592653589793;
local N=math.cos;
local I=math.sin;
local R,n=S.trim,{step=function()end
};
local S=K.nade_sim;
local E=K.inventory;
local d=K.char_velocity;
local w=K.remotes;
if type(S)~="table"then return n;
elseif  type(S.calculateThrowParameters)~="function"then return n;
elseif  type(S.createInitialState)~="function"then return n;
elseif  type(S.createConfig)~="function"then return n;
elseif  type(S.step)~="function"then return n;
end;
local K,P,r,L={["HE Grenade"]=true,Flashbang=true,["Smoke Grenade"]=true,["Decoy Grenade"]=true,["Incendiary Grenade"]=true,Molotov=true},{["HE Grenade"]={radius=0.497488707304,fuse=1.6,restitution=0.4,maxBounces=20},Flashbang={radius=0.61398953199387,fuse=1.5,restitution=0.4,maxBounces=20},["Smoke Grenade"]={radius=0.56614202260971,fuse=0,restitution=0.4,maxBounces=20},["Decoy Grenade"]={radius=0.61398953199387,fuse=1.5,restitution=0.4,maxBounces=20},["Incendiary Grenade"]={radius=0.56614208221436,fuse=2.4,restitution=0.4,maxBounces=20},Molotov={radius=0.92103540897369,fuse=2.4,restitution=0.4,maxBounces=20}},{["Smoke Grenade"]="smoke",["Incendiary Grenade"]="fire",Molotov="fire"},{smoke=14.7,fire=17.6};
local Z=RaycastParams.new();
Z.FilterType=Enum.RaycastFilterType.Exclude;
Z.RespectCanCollide=false;
Z.IgnoreWater=true;
local function X(q,U)q.CollisionGroup=U;
end;
local q=Vector3.new(0,-20,0);
local U=Vector3.new(0,7,0);
local z=Vector3.new(0,1.25,0);
local J=Vector3.new(0,0.08,0);
local y=Vector3.new(0,1,0);
local f=Vector3.new(0,0,1);
local k;
local g,Q,c,H=0,false,0;
local _,s,F,v=0,0,0,{points={},bounces={},ring={},center=nil,key=nil,started=nil};
local function u()local V=o.zonefill;
if type(V)=="table"then V.clear("prediction");
V.clear("prediction_path");
V.clear("prediction_fx");
end;
end;
local function V(e,l)local C=e:WorldToViewportPoint(l);
if C.Z<=0.05 then
    return nil;
end;
return Vector2.new(C.X,C.Y);
end;
local function e(l,C,W,mF)local DF,jF=-C:PointToObjectSpace(W).Z,-C:PointToObjectSpace(mF).Z;
if DF<=0.05 then
    if jF<=0.05 then
        return nil;
    end;
end;
if DF<=0.05 then
    W=(W:Lerp(mF,h((0.05-DF)/(jF-DF),0,1)));
else
    mF=if jF<=0.05 then
        mF:Lerp(W,h((0.05-jF)/(DF-jF),0,1))
    else
        mF;
    end;
    jF,DF=l:WorldToViewportPoint(W),l:WorldToViewportPoint(mF);
    if jF.Z<=0 then
        return nil;
    elseif  DF.Z<=0 then
        return nil;
    end;
    return Vector2.new(jF.X,jF.Y),Vector2.new(DF.X,DF.Y);
end;
local function l(C,W)if typeof(C)~="Vector3"then return nil;
elseif  typeof(W)~="Vector3"then return nil;
elseif  W.Magnitude<0.001 then
    return nil;
end;
local mF=W.Unit;
return CFrame.lookAt(C,C+mF,p(mF.Y)>0.98 and f or y);
end;
local function y(f,C,W,mF)local DF=#C;
for jF=1,DF,1 do
    f[jF]=mF:PointToWorldSpace(W:PointToObjectSpace(C[jF]));
end;
R(f,DF);
end;
local function f(C,W,mF)local DF=#W;
for jF=1,DF,1 do
    C[jF]=W[jF]+mF;
end;
R(C,DF);
end;
local C,W={},0;
local function mF(DF)if W==0 then
    W+=1;
    C[W]=DF;
elseif (DF-C[W]).Magnitude>0.1 then
    W+=1;
    C[W]=DF;
end;
end;
local function DF(jF,hF,bF,KF,SF,oF,tF,GF)local iF,YF=o.zonefill,#oF;
if type(iF)~="table"then return;
elseif  YF<2 then
    return;
end;
W=0;
local OF=YF-1;
for YF=1,OF,1 do
    local OF,TF=e(hF,bF,oF[YF],oF[YF+1]);
    if OF and TF then
        if W>0 then
            if(C[W]-OF).Magnitude>1.5 then
                if W>=2 then
                    R(C,W);
                    iF.stroke(jF,C,false,tF,GF,KF,SF,"base",0.98);
                end;
                W=0;
            end;
        end;
        mF(OF);
        mF(TF);
    elseif  W>=2 then
        R(C,W);
        iF.stroke(jF,C,false,tF,GF,KF,SF,"base",0.98);
        W=0;
    else
        W=0;
    end;
end;
if W>=2 then
    R(C,W);
    iF.stroke(jF,C,false,tF,GF,KF,SF,"base",0.98);
end;
W=0;
end;
local jF={};
local function hF(bF,KF,SF,oF,tF,GF,iF,YF,OF,TF)local xF,pF=o.zonefill,#GF;
if type(xF)~="table"then return;
elseif  pF<2 then
    return;
end;
local AF,MF=h(tonumber(OF)or 0,0,1),h(tonumber(TF)or 0,0,1);
if AF<=0 then
    return;
elseif  MF<=0 then
    return;
end;
jF[1]=0;
for aF=1,pF-1,1 do
    jF[aF+1]=jF[aF]+(GF[aF+1]-GF[aF]).Magnitude;
end;
TF=jF[pF];
if TF<=0.01 then
    return;
end;
OF=TF*AF;
AF=x(0,OF-TF*0.135);
W=0;
TF=pF-1;
for aF=1,TF,1 do
    local TF,BF=jF[aF],jF[aF+1];
    pF=BF-TF;
    if pF>0 then
        if BF>=AF then
            if TF<=OF then
                local BF,NF=h((AF-TF)/pF,0,1),h((OF-TF)/pF,0,1);
                if NF>=BF then
                    local OF,TF=e(KF,SF,GF[aF]:Lerp(GF[aF+1],BF),GF[aF]:Lerp(GF[aF+1],NF));
                    if OF and TF then
                        if W>0 then
                            if(C[W]-OF).Magnitude>1.5 then
                                if W>=2 then
                                    R(C,W);
                                    xF.trail(bF,C,iF,YF,oF,tF,MF);
                                end;
                                W=0;
                            end;
                        end;
                        mF(OF);
                        mF(TF);
                    elseif  W>=2 then
                        R(C,W);
                        xF.trail(bF,C,iF,YF,oF,tF,MF);
                        W=0;
                    else
                        W=0;
                    end;
                end;
            end;
        end;
    end;
end;
if W>=2 then
    R(C,W);
    xF.trail(bF,C,iF,YF,oF,tF,MF);
end;
W=0;
end;
local function e(W,mF,bF,KF,SF,oF)local tF=o.zonefill;
if type(tF)~="table"then return;
end;
for GF=1,#SF,1 do
    local iF=V(mF,SF[GF]);
    if iF then
        tF.point(W,iF,oF,1.7,bF,KF,0.82);
    end;
end;
end;
local function W(mF,bF,KF,SF,oF,tF)local GF,iF=V(bF,oF),o.zonefill;
if GF then
    if type(iF)=="table"then iF.point(mF,GF,tF,3.4,KF,SF,0.98);
end;
end;
return GF;
end;
local function V(mF,bF)if typeof(mF)~="CFrame"then return-math.huge;
elseif  typeof(bF)~="Vector3"then return-math.huge;
end;
return-mF:PointToObjectSpace(bF).Z;
end;
local function mF(bF,KF,SF,oF)if typeof(SF)~="Vector3"then return nil;
end;
local tF=V(KF,SF);
if tF>0.15 then
    local GF=bF:WorldToViewportPoint(SF);
    if GF.Z>0 then
        return Vector2.new(GF.X,GF.Y);
    end;
    return nil;
end;
if typeof(oF)~="Vector3"then return nil;
end;
local GF=V(KF,oF);
if GF<=0.15 then
    return nil;
end;
KF=bF:WorldToViewportPoint(SF:Lerp(oF,h((0.15-tF)/(GF-tF),0,1)));
if KF.Z>0 then
    return Vector2.new(KF.X,KF.Y);
end;
return nil;
end;
local function bF(KF,SF,oF)if V(KF,SF)>0.15 then
    return SF;
end;
local tF,GF;
for iF=1,#oF,1 do
    SF=oF[iF];
    if typeof(SF)=="Vector3"then iF=V(KF,SF);
    if iF>0.15 then
        if tF then
            if iF>tF then
                tF,GF=iF,SF;
            else
            end;
        else
            tF,GF=iF,SF;
        end;
    else
    end;
else
end;
end;
return GF;
end;
local V={};
local function KF(SF,oF,tF,GF,iF,YF,OF,TF)local xF,pF=o.zonefill,#OF;
if type(xF)~="table"then return;
elseif  pF<3 then
    return;
end;
xF.expectFill(SF);
local AF=bF(tF,YF,OF);
if not(AF)then
    return;
end;
local bF,MF=mF(oF,tF,YF,AF),0;
for aF=1,pF,1 do
    YF=mF(oF,tF,OF[aF],AF);
    if YF then
    else
        local mF=oF:WorldToViewportPoint(OF[aF]:Lerp(AF,0.5));
        YF=if mF.Z>0 then
            Vector2.new(mF.X,mF.Y)
        else
            YF;
        end;
        if YF then
            MF+=1;
            V[MF]=YF;
        else
        end;
    end;
    if MF<3 then
        return;
    end;
    R(V,MF);
    xF.stroke(SF,V,true,TF,1.5,GF,iF,"base",0.94);
    if bF then
        xF.draw(SF,bF,V,TF,GF,iF,oF.ViewportSize);
    end;
    return bF,V;
end;
local function mF(bF,SF,oF,tF,GF,iF)local YF=k;
if if YF then
    not bF
else
    not YF then
        u();
        return;
    elseif  YF.weapon~=SF then
        u();
        return;
    elseif  YF.mode~=oF then
        u();
        return;
    elseif  p(YF.rangeScale-tF)>0.001 then
        u();
        return;
    end;
    local OF,TF=YF.throwFrame,l(GF,iF);
    if OF then
        if not(TF)then
            u();
            return;
        end;
    else
        u();
        return;
    end;
    y(v.points,YF.points,OF,TF);
    y(v.bounces,YF.bounces,OF,TF);
    iF=TF:PointToWorldSpace(OF:PointToObjectSpace(YF.endpoint));
    if YF.ring and typeof(YF.ringCenter)=="Vector3"then TF=iF-YF.endpoint;
    f(v.ring,YF.ring,TF);
    v.center=YF.ringCenter+TF;
else
    R(v.ring,0);
    v.center=nil;
end;
TF=j.drawmask();
local j,y,f,xF=TF and G:GetGuiInset()or Vector2.zero,bF.CFrame,h(tonumber(o.nade_path_width)or 2,1,4),o.nade_path_col or O;
local G,O,pF=o.nade_radius_col or xF,SF.."|"..tostring(oF).."|"..tostring(tF),os.clock();
if v.key~=O then
    v.key=O;
    v.started=pF;
elseif  type(v.started)~="number"then v.key=O;
v.started=pF;
end;
OF,tF,SF,oF,GF=(pF-v.started)%2.15;
if OF<1.35 then
    O=h(OF/1.35,0,1);
    tF,SF=O*O*(3-2*O),T(h(O/0.06,0,1),h((1-O)/0.035,0,1))*0.98;
else
    if OF<1.97 then
        pF=h((OF-1.35)/0.62,0,1);
        oF,GF=pF*pF*(3-2*pF),I(B*pF)^0.78*0.98;
    else
    end;
end;
O=o.zonefill;
OF=type(O)=="table";
if OF then
    O.begin("prediction_path");
end;
DF("prediction_path",bF,y,TF,j,v.points,xF,f);
e("prediction_path",bF,TF,j,v.bounces,xF);
pF=W("prediction_path",bF,TF,j,iF,xF);
if OF then
    O.finish("prediction_path");
end;
if OF then
    O.begin("prediction");
end;
local T,e;
if YF.ring then
    if v.center then
        T,e=KF("prediction",bF,y,TF,j,v.center,v.ring,G);
    else
    end;
else
end;
if OF then
    O.finish("prediction");
end;
if OF then
    O.begin("prediction_fx");
end;
hF("prediction_fx",bF,y,TF,j,v.points,xF,f,tF,SF);
if T and e and oF then
    O.pulse("prediction_fx",T,e,oF,G,1.7,TF,j,GF);
elseif  v.center then
elseif  pF then
    if oF then
        O.circle("prediction_fx",pF,26*oF,xF,1.7,TF,j,GF);
    end;
end;
if OF then
    O.finish("prediction_fx");
end;
end;
local function j(G,O)local T=G[#G];
if T then
    if(O-T).Magnitude>0.01 then
        G[#G+1]=O;
    end;
else
    G[#G+1]=O;
end;
end;
local function G(O,T,y)local f=t:Raycast(O+U,q,Z);
O=if f then
    f.Position+f.Normal*0.06
else
    O;
    local e,W=table.create(32),O+z;
    for z=1,32,1 do
        f=B*2*(z-1)/32;
        local B=Vector3.new(N(f),0,I(f));
        local N=t:Raycast(W,B*T,Z);
        local I=O+B*(if N then
            if p(N.Normal.Y)<0.65 then
                h(N.Distance-0.12,0.35,T)
            else
                T
            else
                T);
                N=t:Raycast(I+U,q,Z);
                e[z]=if N then
                    N.Position+N.Normal*0.06
                else
                    I+J;
                    if y then
                        if z%4==0 then
                            if y()then
                                coroutine.yield();
                            end;
                        end;
                    end;
                end;
                return O,e;
            end;
            local function O()if type(E)~="table"then return nil;
        elseif  type(E.peekCurrentEquippedForMovement)~="function"then return nil;
    end;
    local T,B=pcall(E.peekCurrentEquippedForMovement);
    if T then
        if B then
            if B.IsDestroyed then
                return nil;
            elseif  B.IsEquipped==false then
                return nil;
            end;
        else
            return nil;
        end;
    else
        return nil;
    end;
    T=B.Properties;
    if T then
        if T.Class~="Grenade"then return nil;
    elseif  not(K[B.Name])then
        return nil;
    end;
else
    return nil;
end;
return B;
end;
local function T(B)if d then
    local N,I=pcall(d,B);
    if N then
        if typeof(I)=="Vector3"then return I;
    end;
end;
end;
local N=B and(B:FindFirstChild("HumanoidRootPart"));
if N then
    if N:IsA("BasePart")then
        return N.AssemblyLinearVelocity;
    end;
end;
return Vector3.zero;
end;
local function B()local N,I,E=O(),t.CurrentCamera,Y.Character;
if N then
    if I then
        if E then
            if E:IsDescendantOf(t)then
                if E:GetAttribute("Dead")==true then
                    return nil;
                end;
            else
                return nil;
            end;
        else
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
local O=E.PrimaryPart or E:FindFirstChild("HumanoidRootPart");
if O then
    if not(O:IsA("BasePart"))then
        return nil;
    end;
else
    return nil;
end;
local d,q=i:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)and"Near"or"Far",N.Properties;
local i=x(0.01,(tonumber(q and q.Range)or 60)/40);
i=if Y:GetAttribute("IsCrouching")==true then
    i*0.8
else
    i;
    local U,z=O.Position,I.CFrame.LookVector;
    q,O=S.calculateThrowParameters(U,z,d,i);
    if typeof(q)~="Vector3"then return nil;
elseif  typeof(O)~="Vector3"then return nil;
end;
return N,I,E,d,i,q,O,z,U;
end;
local i={};
local function O(N,I,E)local d,q,q,U,z,J,y,f,e=B();
if not(d)then
    return nil;
end;
local W=P[d.Name];
if not(W)then
    return nil;
end;
local DF,hF=T(q),t:GetServerTimeNow();
local bF,KF,SF=S.createInitialState(J,y,U,DF,z,hF),d.Name=="Molotov"or d.Name=="Incendiary Grenade",W.fuse and W.fuse>0 and W.fuse or nil;
hF=S.createConfig(W.radius,z,U=="Near",SF,KF and 0.1 or nil,KF or nil);
hF.restitution=W.restitution or hF.restitution;
hF.maxBounces=W.maxBounces or hF.maxBounces;
SF,W=t:FindFirstChild("Debris"),0;
if SF then
    W=1;
    i[W]=SF;
else
end;
W+=1;
i[W]=q;
R(i,W);
Z.FilterDescendantsInstances=i;
q=Y:GetAttribute("Team");
KF,W=pcall,q=="Terrorists"and"TGrenade"or q=="Counter-Terrorists"and"CTGrenade";
KF(X,Z,W or"Default");
q=S.Constants or{};
SF=tonumber(I)or tonumber(q.FIXED_TIMESTEP)or 0.0078125;
local t,Y,X,oF,tF=M((tonumber(q.MAX_SIMULATION_TIME)or 10)/SF)+2,x(1,A(0.0625/SF+0.5)),{bF.position},{},bF.position;
KF,W=0;
q=0;
for A=1,t,1 do
    local t,A=S.step(bF,hF,Z,SF);
    tF=t.position;
    KF+=1;
    if A then
        if A.type=="bounce"then oF[#oF+1]=A.position;
        j(X,A.position);
    else
        W=A;
    end;
else
end;
if KF>=Y or A or t.isAtRest then
    j(X,t.position);
    KF=0;
else
end;
if W then
    bF=t;
    break;
elseif  t.isAtRest then
    bF=t;
    break;
end;
q+=1;
if q>=8 then
    if N then
        if N()then
            coroutine.yield();
        end;
    end;
    q=0;
else
end;
bF=t;
end;
j(X,tF);
q,hF,KF=r[d.Name];
if q then
    if E~=false then
        hF,KF=G(tF,L[q],N);
    else
    end;
else
end;
return{points=X,bounces=oF,endpoint=tF,ringCenter=hF,ring=KF,weapon=d.Name,mode=U,rangeScale=z,rootPosition=e,aimLook=f,velocity=DF,throwFrame=l(J,y),exact=I==nil,computedAt=os.clock(),reason=W and W.type or"rest"};
end;
local function j(S)if type(S)~="table"then return;
elseif  K[S.Weapon]then
    if type(S.Physics)~="table"then return;
end;
else
    return;
end;
local K,t=S.Physics,P[S.Weapon]or{};
local G,Y,A,M=tonumber(K.Radius),tonumber(K.FuseTime),tonumber(K.Restitution),tonumber(K.MaxBounces);
if G then
    if G>0 then
        t.radius=G;
    end;
end;
if Y then
    if Y>=0 then
        t.fuse=Y;
    end;
end;
if A then
    t.restitution=A;
end;
if M then
    t.maxBounces=M;
end;
P[S.Weapon]=t;
end;
local function K(S)if type(S)~="table"then return;
elseif  type(S.Voxels)~="table"then return;
end;
local t=S.Voxels;
S=#t;
if S==0 then
    return;
end;
local G,Y=0,0;
for A=1,S,1 do
    local M=t[A].Position;
    G,Y=G+M.X,Y+M.Z;
end;
local A,M,N=G/S,Y/S,0;
for G=1,S,1 do
    local S=t[G];
    local t,G=S.Position.X-A,S.Position.Z-M;
    N=x(N,a(t*t+G*G)+(tonumber(S.Size)or 0)*0.5);
end;
if N>0 then
    L.smoke=x(L.smoke,h(N,8,24));
end;
end;
local function S(t)if type(t)~="table"then return;
elseif  typeof(t.Position)~="Vector3"then return;
elseif  type(t.Voxels)~="table"then return;
end;
local G=t.Voxels;
local Y=#G;
if Y<2 then
    return;
else
    local A=tonumber(t.Duration);
    if A then
        if A<2 then
            return;
        end;
    else
        return;
    end;
end;
local A,M=t.Position,0;
for N=1,Y,1 do
    t=G[N];
    local G,Y,I=t.Position,(tonumber(t.SizeX)or 0)*0.5,(tonumber(t.SizeZ)or 0)*0.5;
    local t,E=G.X-A.X,G.Z-A.Z;
    for A=-1,1,2 do
        for d=-1,1,2 do
            N,G=t+Y*A,E+I*d;
            M=x(M,a(N*N+G*G));
        end;
    end;
end;
if M>0 then
    L.fire=x(L.fire,h(M,8,24));
end;
end;
local function h(t,G)if type(t)~="table"then return;
elseif  type(t.Listen)~="function"then return;
end;
local Y,x=pcall(t.Listen,G);
if Y then
    if type(x)=="function"then b.adopt(x);
end;
end;
end;
local function t()if type(w)~="table"then return;
elseif  not(b.alive())then
    return;
end;
h(w.Projectile and w.Projectile.Spawn,j);
h(w.VFX and w.VFX.CreateVoxelSmoke,K);
h(w.VFX and w.VFX.CreateVoxelFire,S);
end;
b.spawn(t);
local function j()local h,K=os.clock(),_;
return h>=K;
end;
local function h(K,S,t,G)if Q then
    return;
end;
Q,g=true,K;
H={generation=c,weapon=S,mode=t,rangeScale=G,thread=coroutine.create(O)};
end;
local function K(S,t)if type(S)~="table"or S.weapon~=t.weapon or S.mode~=t.mode then
    return false;
elseif  type(S.rangeScale)~="number"then return false;
elseif  type(t.rangeScale)~="number"then return false;
elseif  p(S.rangeScale-t.rangeScale)>0.001 then
    return false;
elseif  type(S.points)~="table"then return false;
elseif #S.points<1 then
    return false;
elseif  type(S.bounces)~="table"then return false;
elseif  typeof(S.endpoint)~="Vector3"then return false;
elseif  typeof(S.rootPosition)~="Vector3"then return false;
elseif  typeof(S.aimLook)~="Vector3"then return false;
elseif  typeof(S.velocity)~="Vector3"then return false;
elseif  typeof(S.throwFrame)~="CFrame"then return false;
elseif  type(S.computedAt)~="number"then return false;
elseif  S.computedAt~=S.computedAt then
    return false;
elseif  S.exact~=true then
    return false;
end;
t=S.points;
for G=1,#t,1 do
    if typeof(t[G])~="Vector3"then return false;
end;
end;
t=S.bounces;
for G=1,#t,1 do
    if typeof(t[G])~="Vector3"then return false;
end;
end;
if S.ring~=nil then
    t=S.ring;
    if type(t)~="table"then return false;
elseif #t<3 then
    return false;
elseif  typeof(S.ringCenter)~="Vector3"then return false;
end;
for G=1,#t,1 do
    if typeof(t[G])~="Vector3"then return false;
end;
end;
elseif  S.ringCenter~=nil then
    return false;
end;
return true;
end;
local function S()local t=H;
if not(t)then
    return;
end;
_=os.clock()+(k and 7.5E-4 or 0.0015);
local G,Y=coroutine.resume(t.thread,j);
if not(G)then
    if H==t then
        H,Q=nil,false;
    end;
    return;
end;
if coroutine.status(t.thread)~="dead"then return;
elseif  H~=t then
    return;
end;
H,Q=nil,false;
if K(Y,t)then
    if t.generation==c then
        if o.nade_path==true then
            k=Y;
        end;
    end;
end;
end;
local function j()if Q then
    c+=1;
end;
Q,H,k,g,s,F=false,nil,nil,0,0,0;
R(v.points,0);
R(v.bounces,0);
R(v.ring,0);
v.center=nil;
v.started=nil;
v.key=nil;
u();
end;
local function K(t,G,Y,x)return t~=nil and t.weapon==G and t.mode==Y and p(t.rangeScale-x)<=0.001;
end;
n.step=function()if o.nade_path~=true then
    if k then
        j();
    elseif  Q then
        j();
    else
        u();
    end;
    return;
end;
local o,t,G,Y,x,p,A,M,a=B();
if not(o)then
    if k then
        j();
    elseif  Q then
        j();
    else
        u();
    end;
    return;
end;
local j,B,N=os.clock(),T(G),o.Name;
o=K(k,N,Y,x);
G=not o;
G=if o then
    (a-k.rootPosition).Magnitude>=0.02 or M:Dot(k.aimLook)<=0.9999995 or(B-k.velocity).Magnitude>=0.2
else
    G;
    if G then
        F=j;
        if H then
            c+=1;
            Q,H,g=false,nil,0;
        end;
        if if o then
            j-s>=0.011111111111111112
        else
            not o then
                M,a=pcall(O,nil,0.03125,true);
                s=j;
                if M then
                    if a then
                        k=a;
                    end;
                end;
            end;
        end;
        if not(Q)then
            if K(k,N,Y,x)then
                o=j-F;
                G=k.exact~=true and o>=0.04 or k.exact==true and o>=0.04 and j-k.computedAt>=0.3;
                if G then
                    if j-g>=0.04 then
                        h(j,N,Y,x);
                    end;
                end;
            end;
        end;
        S();
        if K(k,N,Y,x)then
            mF(t,N,Y,x,p,A);
        else
            u();
        end;
    end;
    b.teardown(function()c+=1;
    Q,H,k=false,nil,nil;
    R(v.points,0);
    R(v.bounces,0);
    R(v.ring,0);
    v.center=nil;
    v.started=nil;
    v.key=nil;
    u();
    table.clear(C);
    table.clear(jF);
    table.clear(V);
    table.clear(i);
end);
return n;
end;
D.S=function()local j=D.load("b");
local h,b=D.load("q"),D.load("a");
local K,S=D.load("j"),D.load("u");
local o=h.world;
local t=j.workspace;
local G=j.guiservice;
local i=j.http;
local Y=j.collection;
local O=j.lp;
local T=h.white;
local x=h.black;
local h=math.clamp;
local p=math.min;
local A=math.max;
local M=math.abs;
local a=math.floor;
local B,N=math.sqrt,3.141592653589793;
local I=math.cos;
local R=math.sin;
local n=math.exp;
local E=string.sub;
local d,w,P=string.format,{step=function()end
},{["HE Grenade"]="rbxassetid://111110976385167",Flashbang="rbxassetid://132038996524430",["Smoke Grenade"]="rbxassetid://137305344844339",["Decoy Grenade"]="rbxassetid://81385239843859",["Incendiary Grenade"]="rbxassetid://81255981095065",Molotov="rbxassetid://95390644612614",Bomb="rbxassetid://80566367391881"};
local r=K.nade_sim;
local L=K.remotes;
if type(r)~="table"then return w;
elseif  type(L)~="table"then return w;
end;
local K=t:FindFirstChild("Debris");
local Z=j.screen(2147480000);
if not Z then
    return w;
end;
b.own(Z);
local X=RaycastParams.new();
X.FilterType=Enum.RaycastFilterType.Exclude;
X.RespectCanCollide=false;
X.IgnoreWater=true;
local function q(U,z)U.CollisionGroup=z;
end;
pcall(q,X,"Default");
local U,z,J,y,f={},{},{},{},{};
local k=Vector3.new(0,-20,0);
local g=Vector3.new(0,7,0);
local Q=Vector3.new(0,1.25,0);
local c=Vector3.new(0,0.08,0);
local H=Vector3.new(0,1.35,0);
local function _(s)if type(Drawing)~="table"then return nil;
elseif  type(Drawing.new)~="function"then return nil;
end;
local F,v=pcall(Drawing.new,s);
if F then
    if not(v)then
        return nil;
    end;
else
    return nil;
end;
v.Visible=false;
v.Transparency=1;
if s=="Line"then v.Thickness=1;
end;
return v;
end;
local function s(F)if F then
    pcall(F.Remove,F);
end;
end;
local function F(v,u,V,e)if type(V)~="table"then return false;
end;
local l,C,W,mF=p(v.X,u.X),p(v.Y,u.Y),A(v.X,u.X),A(v.Y,u.Y);
for DF=1,#V,1 do
    v=V[DF];
    if typeof(v)=="Instance"then if v.Parent then
        if v.Visible then
            DF,u=v.AbsolutePosition+e,v.AbsoluteSize;
            if u.X>0 then
                if u.Y>0 then
                    if l<DF.X+u.X then
                        if W>DF.X then
                            if C<DF.Y+u.Y then
                                if mF>DF.Y then
                                    return true;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
return false;
end;
local v={Camera=nil};
v.CFrame=CFrame.new();
v.ViewportSize=Vector2.zero;
v.FieldOfView=70;
v.Override=false;
local function u()local V=o.view;
if type(V)=="table"then if type(V.Resolve)=="function"then local e,l=pcall(V.Resolve);
if e then
    if type(l)=="table"then if typeof(l.CFrame)=="CFrame"then if typeof(l.ViewportSize)=="Vector2"then return l;
end;
end;
end;
end;
end;
end;
V=t.CurrentCamera;
if not V then
    return nil;
end;
v.Camera=V;
v.CFrame=V.CFrame;
v.ViewportSize=V.ViewportSize;
v.FieldOfView=V.FieldOfView;
return v;
end;
local function v(V,e)local l=o.view;
if type(l)=="table"then if type(l.Project)=="function"then local C,W,mF,DF=pcall(l.Project,e,V);
if C then
    return W,mF,DF;
end;
end;
end;
l=V and V.Camera;
if not l then
    return nil,false,-math.huge;
end;
local V,C=l:WorldToViewportPoint(e);
return Vector2.new(V.X,V.Y),C,V.Z;
end;
local function V(e,l)local C,W,W=v(e,l);
if typeof(C)~="Vector2"then return nil;
elseif  type(W)~="number"then return nil;
elseif  W<=0.05 then
    return nil;
end;
return C;
end;
local function e(l,C)if type(l)~="table"then return-math.huge;
elseif  typeof(l.CFrame)~="CFrame"then return-math.huge;
elseif  typeof(C)~="Vector3"then return-math.huge;
end;
return-l.CFrame:PointToObjectSpace(C).Z;
end;
local function l(C,W,mF)if typeof(W)~="Vector3"then return nil;
end;
local DF=e(C,W);
if DF>0.15 then
    local jF,hF,hF=v(C,W);
    if typeof(jF)=="Vector2"then if type(hF)=="number"then if hF>0 then
        return jF;
    end;
end;
end;
return nil;
end;
if typeof(mF)~="Vector3"then return nil;
end;
local jF=e(C,mF);
if jF<=0.15 then
    return nil;
end;
local hF,bF,bF=v(C,W:Lerp(mF,h((0.15-DF)/(jF-DF),0,1)));
if typeof(hF)=="Vector2"then if type(bF)=="number"then if bF>0 then
    return hF;
end;
end;
end;
return nil;
end;
local function v(C,W,mF)if e(C,W)>0.15 then
    return W;
end;
local DF,jF;
for hF=1,#mF,1 do
    W=mF[hF];
    if typeof(W)=="Vector3"then hF=e(C,W);
    if hF>0.15 then
        if DF then
            if hF>DF then
                DF,jF=hF,W;
            else
            end;
        else
            DF,jF=hF,W;
        end;
    else
    end;
else
end;
end;
return jF;
end;
local e=Instance.new("ImageLabel");
e.AnchorPoint=Vector2.new(0.5,0.5);
e.BackgroundTransparency=1;
e.BorderSizePixel=0;
e.Size=UDim2.fromOffset(34,34);
e.ScaleType=Enum.ScaleType.Fit;
e.Visible=false;
e.ZIndex=2;
e.Parent=Z;
local function C()local W=Instance.new("ImageLabel");
W.AnchorPoint=Vector2.new(0.5,0.5);
W.BackgroundTransparency=1;
W.BorderSizePixel=0;
W.Size=UDim2.fromOffset(30,30);
W.ScaleType=Enum.ScaleType.Fit;
W.Visible=false;
W.ZIndex=2;
W.Parent=Z;
local Z=Instance.new("TextLabel");
Z.AnchorPoint=Vector2.new(0.5,0);
Z.BackgroundTransparency=1;
Z.BorderSizePixel=0;
Z.Position=UDim2.new(0.5,0,1,2);
Z.Size=UDim2.fromOffset(90,18);
Z.Font=Enum.Font.GothamBold;
Z.TextSize=13;
Z.TextStrokeColor3=x;
Z.TextStrokeTransparency=0;
Z.TextXAlignment=Enum.TextXAlignment.Center;
Z.TextYAlignment=Enum.TextYAlignment.Center;
Z.Visible=false;
Z.ZIndex=3;
Z.Parent=W;
local mF=Instance.new("UIGradient");
mF.Enabled=false;
mF.Rotation=0;
mF.Offset=Vector2.zero;
mF.Parent=Z;
return{image=W,text=Z,grad=mF};
end;
local Z,W,mF,DF={},0,{},0;
local function jF(hF)local bF=Z[hF];
if bF then
else
    bF=C();
    Z[hF]=bF;
    if hF>W then
        W=hF;
    end;
end;
return bF;
end;
local C=NumberSequence.new(0);
local hF,bF,KF,SF=ColorSequence.new(T),{},false;
local oF,tF,GF={},0,{};
local iF=math.random();
local function YF()if SF then
    SF.Visible=false;
end;
local OF=tF;
for TF=1,OF,1 do
    local OF=oF[TF];
    if OF then
        OF.Visible=false;
    end;
end;
end;
local function OF()e.Visible=false;
YF();
end;
local function TF(xF)local pF=xF.text;
if type(pF)~="string"then YF();
return;
elseif  pF==""then YF();
return;
end;
local YF=o.esp_set;
local AF,MF,aF,BF=tonumber(type(YF)=="table"and YF.tSz)or 13,S.face(),xF.position.Y+xF.size*0.5+2,xF.textcolor or T;
YF=xF.textgradientcolor or BF;
if xF.textgradient~=true then
    local S=tF;
    for NF=1,S,1 do
        local IF=oF[NF];
        if IF then
            IF.Visible=false;
        end;
    end;
    SF=SF or _("Text");
    S=SF;
    if S then
        S.Center=true;
        S.Size=AF;
        S.Font=MF;
        S.Text=pF;
        S.Color=BF;
        S.Outline=true;
        S.OutlineColor=x;
        S.Transparency=1;
        S.Position=Vector2.new(xF.position.X,aF);
        S.Visible=true;
    end;
    return;
end;
if SF then
    SF.Visible=false;
end;
local S,NF=#pF,0;
for IF=1,S,1 do
    local RF=oF[IF];
    if RF then
    else
        RF=_("Text");
        oF[IF]=RF;
        if IF>tF then
            tF=IF;
        end;
    end;
    local _=0;
    if RF then
        RF.Center=false;
        RF.Size=AF;
        RF.Font=MF;
        RF.Text=E(pF,IF,IF);
        RF.Outline=true;
        RF.OutlineColor=x;
        RF.Transparency=1;
        _=RF.TextBounds.X;
    else
    end;
    GF[IF]=_;
    NF+=_;
end;
AF,pF=xF.position.X-NF*0.5,os.clock();
for x=1,S,1 do
    MF=oF[x];
    if MF then
        xF=R((S>1 and(x-1)/(S-1)or 0)*N+pF*2+iF*N*2)*0.5+0.5;
        MF.Color=BF:Lerp(YF,xF);
        MF.Position=Vector2.new(AF,aF);
        MF.Visible=true;
        AF+=GF[x];
    else
    end;
end;
xF,YF=S+1,tF;
for S=xF,YF,1 do
    BF=oF[S];
    if BF then
        BF.Visible=false;
    end;
end;
end;
local function S()if KF then
    if typeof(bF.position)~="Vector2"then OF();
    return;
end;
else
    OF();
    return;
end;
e.Position=UDim2.fromOffset(bF.position.X,bF.position.Y);
e.Size=UDim2.fromOffset(bF.size,bF.size);
e.Image=bF.asset;
e.ImageColor3=bF.color;
e.ImageTransparency=0;
e.Visible=true;
TF(bF);
end;
local function x()local _=W;
for e=1,_,1 do
    local _=Z[e];
    if _ then
        _.image.Visible=false;
        _.text.Visible=false;
    end;
end;
end;
local function _()local e=DF;
for iF=1,e,1 do
    local YF=mF[iF];
    if YF then
        local TF=jF(iF);
        local jF,iF,xF=TF.image,TF.text,TF.grad;
        jF.Position=UDim2.fromOffset(YF.position.X,YF.position.Y);
        jF.Size=UDim2.fromOffset(YF.size,YF.size);
        jF.Image=YF.asset;
        jF.ImageColor3=YF.color;
        jF.ImageTransparency=0;
        jF.Visible=true;
        jF=YF.textcolor or T;
        local TF,pF=YF.textgradientcolor or jF,YF.text~=nil and YF.textgradient==true;
        xF.Enabled=pF;
        xF.Rotation=0;
        xF.Offset=Vector2.zero;
        xF.Transparency=C;
        xF.Color=ColorSequence.new(jF,TF);
        if YF.text then
            iF.Text=YF.text;
            iF.TextColor3=pF and T or jF;
            iF.TextTransparency=0;
            iF.TextStrokeTransparency=0;
            iF.Visible=true;
        else
            iF.Text="";
            iF.TextColor3=T;
            iF.Visible=false;
        end;
    end;
end;
local jF,iF=DF+1,W;
for YF=jF,iF,1 do
    e=Z[YF];
    if e then
        e.image.Visible=false;
        e.text.Text="";
        e.text.Visible=false;
        YF=e.grad;
        YF.Enabled=false;
        YF.Rotation=0;
        YF.Offset=Vector2.zero;
        YF.Transparency=C;
        YF.Color=hF;
    end;
end;
end;
local function e(C,jF,hF,iF,YF,TF,xF,pF,AF,MF,aF)local BF=V(C,iF);
if BF then
    if F(BF,BF,jF,hF)then
        return;
    end;
else
    return;
end;
DF+=1;
hF=mF[DF];
if hF then
else
    hF={};
    mF[DF]=hF;
end;
hF.position=BF;
hF.size=AF;
hF.asset=YF;
hF.color=TF;
hF.text=xF;
hF.textcolor=pF;
hF.textgradient=MF==true;
hF.textgradientcolor=aF;
end;
local function C(jF,hF,iF,YF,TF)local xF=V(jF,YF);
if xF then
    if F(xF,xF,hF,iF)then
        return;
    end;
else
    return;
end;
bF.position=xF;
bF.size=34;
bF.asset=P.Bomb;
bF.color=o.bomb_icon_col or T;
bF.text=type(TF)=="number"and d("%.1fs",TF)or nil;
bF.textcolor=o.bomb_timer_col or T;
bF.textgradient=o.bomb_timer_grad==true;
bF.textgradientcolor=o.bomb_timer_grad_col or bF.textcolor;
KF=true;
end;
local function d()local F,V={K},O.Character;
if V then
    F[2]=V;
end;
X.FilterDescendantsInstances=F;
end;
local function F(V,jF)d();
local d=t:Raycast(V+g,k,X);
V=if d then
    d.Position+d.Normal*0.06
else
    V;
    local hF,bF=table.create(32),V+Q;
    for Q=1,32,1 do
        d=N*2*(Q-1)/32;
        local N=Vector3.new(I(d),0,R(d));
        local I=t:Raycast(bF,N*jF,X);
        local R=V+N*(if I then
            if M(I.Normal.Y)<0.65 then
                h(I.Distance-0.12,0.35,jF)
            else
                jF
            else
                jF);
                I=t:Raycast(R+g,k,X);
                hF[Q]=if I then
                    I.Position+I.Normal*0.06
                else
                    R+c;
                end;
                return V,hF;
            end;
            local function N(I,R,d)if type(I)~="table"then return nil;
        elseif #I==0 then
            return nil;
        end;
        local X,k=Vector3.zero,0;
        for g=1,#I,1 do
            local Q=I[g];
            if type(Q)=="table"then if typeof(Q.Position)=="Vector3"then local g,c=X+Q.Position,k+1;
            X,k=g,c;
        else
        end;
    else
    end;
end;
if k==0 then
    return nil;
end;
local g,Q=typeof(d)=="Vector3"and d or X/k,0;
for X=1,#I,1 do
    d=I[X];
    if type(d)=="table"then if typeof(d.Position)=="Vector3"then local I,k=M(d.Position.X-g.X),M(d.Position.Z-g.Z);
    if R=="smoke"then X=A(0,tonumber(d.Size)or 0)*0.5;
    Q=A(Q,B(I*I+k*k)+X);
else
    local M,X=I+A(0,tonumber(d.SizeX)or 0)*0.5,k+A(0,tonumber(d.SizeZ)or 0)*0.5;
    Q=A(Q,B(M*M+X*X));
end;
else
end;
else
end;
end;
return g,h(if Q<=0 then
    R=="smoke"and 14.7 or 17.6
else
    Q,2,40);
end;
local function M(B)if B=="Smoke Grenade"then return"smoke";
end;
if B=="Molotov"then return"fire";
elseif  B=="Incendiary Grenade"then return"fire";
end;
return nil;
end;
local function B(I,R)local d,X,k=os.clock(),10;
for g=#f,1,-1 do
    local Q=f[g];
    if d-Q.time>2.5 then
        table.remove(f,g);
    else
        if M(Q.weapon)==R then
            local R=(Q.position-I).Magnitude;
            if R<X then
                X,k=R,Q;
            else
            end;
        else
        end;
    end;
end;
if k then
    table.remove(f,table.find(f,k));
    return k.weapon;
end;
return nil;
end;
local function I(R)local d=z[R];
if not(d)then
    return;
end;
local X=#U;
local k=U[X];
U[d]=k;
U[X]=nil;
z[R]=nil;
if k then
    if d~=X then
        z[k.key]=d;
    end;
end;
end;
local function R(d,X,k)local g=z[d.key];
if g then
    if U[g]==d then
        local g=K;
        d.instance=g:FindFirstChild(X..k)or d.instance;
    end;
end;
end;
local function d(X,k,g,Q,c,V)if k==nil then
    return nil;
end;
k=tostring(k);
local jF,hF=N(g,X,Q);
if not(jF)then
    return nil;
end;
g,Q=F(jF,hF);
local N,F=X..":"..k,os.clock();
jF=z[N];
local bF=jF and U[jF];
if bF then
else
    bF={id=k,key=N,kind=X,created=F};
    U[#U+1]=bF;
    z[N]=#U;
end;
bF.center=g;
bF.ring=Q;
bF.radius=hF;
bF.team=V or bF.team;
N=tonumber(c);
if N then
    if N>0 then
        bF.expires=F+N;
    elseif  not(bF.expires)then
        bF.expires=F+20;
    end;
elseif  not(bF.expires)then
    bF.expires=F+20;
end;
V=B(g,X);
if V then
    bF.weapon=V;
end;
if not(bF.weapon)then
    bF.weapon=X=="smoke"and"Smoke Grenade"or"Molotov";
end;
task.defer(R,bF,X=="smoke"and"VoxelSmoke_"or"VoxelFire_",k);
return bF;
end;
local function B(N)if N~=nil then
    I("smoke:"..tostring(N));
end;
end;
local function N(R)if R~=nil then
    I("fire:"..tostring(R));
end;
end;
local function I(R)if type(R)=="table"then d("smoke",R.SmokeId,R.Voxels,nil,R.Duration,R.Team);
end;
end;
local function R(X)if type(X)=="table"then d("fire",X.FireId,X.Voxels,X.Position,X.Duration,nil);
end;
end;
local function X(k)if type(k)~="table"then return;
elseif  k.FireId==nil then
    return;
end;
local g=z["fire:"..tostring(k.FireId)];
local Q=g and U[g];
local c,F,V,jF,hF=Q and Q.center or nil,Q and Q.expires,Q and Q.weapon,Q and Q.created,Q and Q.instance;
g=d("fire",k.FireId,k.Voxels,c,nil,nil);
if g then
    if Q then
        g.expires=F;
        g.weapon=V;
        g.created=jF;
        g.instance=hF;
    end;
end;
end;
local function k(g)return{simulationTime=g.elapsed or 0,bounceCount=g.bounces or 0,isGrounded=false,isAtRest=false,hasTouched=(g.bounces or 0)>0,accumulatedTime=0,position=g.position,velocity=g.velocity,angularVelocity=Vector3.zero,timestamp=g.starttime,isJumpThrow=g.jump==true};
end;
local function g(Q)local c,F=k(Q),Q.physics;
Q=tonumber(F.FuseTime);
Q=if Q then
    if Q<=0 then
        nil
    else
        Q
    else
        nil;
        local k=r.createConfig(tonumber(F.Radius)or 0.5,1,false,Q,nil,nil);
        k.restitution=tonumber(F.Restitution)or k.restitution;
        k.maxBounces=tonumber(F.MaxBounces)or k.maxBounces;
        Q=RaycastParams.new();
        Q.FilterType=Enum.RaycastFilterType.Exclude;
        Q.RespectCanCollide=false;
        Q.IgnoreWater=true;
        local V,jF={K},O.Character;
        if jF then
            V[2]=jF;
        end;
        Q.FilterDescendantsInstances=V;
        pcall(q,Q,F.CollisionGroup or"Default");
        V=r.Constants or{};
        local hF,bF=h(tonumber(F.Step)or tonumber(V.FIXED_TIMESTEP)or 0.0078125,0.001,0.05),tonumber(V.MAX_SIMULATION_TIME)or 10;
        V=math.ceil(A(0,bF-c.simulationTime)/hF)+2;
        for h=1,p(12000,V),1 do
            jF,bF=r.step(c,k,Q,hF);
            if jF.isAtRest then
                c=jF;
                break;
            elseif  bF then
                if bF.type~="bounce"then c=jF;
                break;
            end;
        end;
        c=jF;
    end;
    return c.position;
end;
local function h(k,Q)local c,F=pcall(g,k);
if c then
    if typeof(F)~="Vector3"then return;
elseif  k.generation~=Q then
    return;
end;
else
    return;
end;
Q=y[k.id];
if Q then
    if J[Q]==k then
        k.endpoint=F;
    end;
end;
end;
local function k(g)if g.weapon~="HE Grenade"then return;
end;
local Q=(g.generation or 0)+1;
g.generation=Q;
if typeof(g.position)~="Vector3"then return;
elseif  typeof(g.velocity)~="Vector3"then return;
elseif  type(g.physics)~="table"then return;
end;
task.defer(h,g,Q);
end;
local function h(g)J[#J+1]=g;
y[g.id]=#J;
end;
local function g(Q)local c=y[Q.id];
if c then
    if J[c]==Q then
        local c=K;
        Q.model=c:FindFirstChild(Q.id)or Q.model;
        Q.modelseen=Q.model~=nil or Q.modelseen;
    end;
end;
end;
local function Q(c)if type(c)~="table"then return;
elseif  c.Id==nil then
    return;
elseif  not(P[c.Weapon])then
    return;
end;
if type(c.State)~="table"then return;
elseif  type(c.Physics)~="table"then return;
end;
if typeof(c.State.Position)~="Vector3"then return;
elseif  typeof(c.State.Velocity)~="Vector3"then return;
end;
local F,V=tostring(c.Id),os.clock();
local jF={id=F,weapon=c.Weapon,position=c.State.Position,velocity=c.State.Velocity,starttime=tonumber(c.State.StartTime)or t:GetServerTimeNow(),elapsed=0,bounces=0,jump=c.State.IsJumpThrow==true,physics=c.Physics,group=c.Physics.CollisionGroup,born=V,expires=V+12,model=K:FindFirstChild(F)};
jF.modelseen=jF.model~=nil;
V=y[F];
if V then
    J[V]=jF;
else
    h(jF);
end;
k(jF);
task.defer(g,jF);
end;
local function g(c)if type(c)~="table"then return;
elseif  c.Id==nil then
    return;
end;
local F=y[tostring(c.Id)];
local V=F and J[F];
if not(V)then
    return;
end;
if typeof(c.Position)=="Vector3"then V.position=c.Position;
end;
if typeof(c.Velocity)=="Vector3"then V.velocity=c.Velocity;
end;
V.bounces=tonumber(c.BounceIndex)or V.bounces or 0;
F=tonumber(c.Timestamp);
if F then
    c=tonumber(V.starttime)or F;
    V.starttime=c;
    V.elapsed=A(tonumber(V.elapsed)or 0,F-c);
end;
k(V);
end;
local function k(c)local F=J[c];
if not(F)then
    return;
end;
local V=#J;
local jF=J[V];
J[c]=jF;
J[V]=nil;
y[F.id]=nil;
if jF then
    if c~=V then
        y[jF.id]=c;
    end;
end;
end;
local function c(F)if type(F)~="table"then return;
elseif  F.Id==nil then
    return;
end;
local V=y[tostring(F.Id)];
local jF=V and J[V];
local hF,bF=F.Grenade or jF and jF.weapon,typeof(F.Position)=="Vector3"and F.Position or jF and jF.position;
if V then
    k(V);
end;
if hF then
    if typeof(bF)~="Vector3"then return;
end;
else
    return;
end;
V=os.clock();
f[#f+1]={weapon=hF,position=bF,time=V};
jF=M(hF);
if not jF then
    return;
end;
local M,k=10;
for iF=1,#U,1 do
    F=U[iF];
    if F.kind==jF then
        if V-F.created<1.5 then
            iF=(F.center-bF).Magnitude;
            if iF<M then
                M,k=iF,F;
            else
            end;
        else
        end;
    else
    end;
end;
if k then
    k.weapon=hF;
end;
end;
local function M(k)if typeof(k)~="Instance"then return;
elseif  not(k:IsA("Model"))then
    return;
end;
local F=k:GetAttribute("GrenadeName");
if not(P[F])then
    return;
end;
local V=k.Name;
local jF=y[V];
local hF=jF and J[jF];
if hF then
    hF.model=k;
    hF.modelseen=true;
    return;
end;
jF,hF=pcall(k.GetPivot,k);
if not jF then
    return;
end;
jF=os.clock();
h({id=V,weapon=F,position=hF.Position,model=k,modelseen=true,born=jF,expires=jF+12});
end;
local function h(k,F,V)local jF,hF={},k:GetChildren();
for bF=1,#hF,1 do
    local iF=hF[bF];
    if iF:IsA("BasePart")then
        bF=iF.Size;
        if F=="smoke"then local YF,TF=#jF+1,{Position=iF.Position};
        TF.Size,jF[YF]=A(bF.X,bF.Z),TF;
    else
        jF[#jF+1]={Position=iF.Position,SizeX=bF.X,SizeZ=bF.Z};
    end;
end;
end;
hF=d(F,V,jF,nil,nil,nil);
if hF then
    hF.instance=k;
    hF.expires=math.huge;
end;
end;
local function d()local k=Y:GetTagged("Grenade");
for F=1,#k,1 do
    M(k[F]);
end;
k=K:GetChildren();
for F=1,#k,1 do
    local V=k[F];
    F=V.Name;
    if E(F,1,11)=="VoxelSmoke_"then local k=E(F,12);
    if not(z["smoke:"..k])then
        h(V,"smoke",k);
    end;
elseif  E(F,1,10)=="VoxelFire_"then local k=E(F,11);
if not(z["fire:"..k])then
    h(V,"fire",k);
end;
end;
end;
end;
local function h(E,k)if type(E)~="table"then return;
elseif  type(E.Listen)~="function"then return;
end;
local F,V=pcall(E.Listen,k);
if F then
    if type(V)=="function"then b.adopt(V);
end;
end;
end;
local function E(k)local F=k.model;
if F then
    if F.Parent then
        local V=F.PrimaryPart;
        if V then
            k.position=V.Position;
            return V.Position;
        end;
        local V,jF=pcall(F.GetPivot,F);
        if V then
            k.position=jF.Position;
            return jF.Position;
        end;
        return k.position;
    end;
end;
if not(F)then
    local F=K;
    local V=F:FindFirstChild(k.id);
    if V then
        if V:IsA("Model")then
            k.model=V;
            k.modelseen=true;
            return E(k);
        end;
    end;
end;
if k.modelseen then
    k.expires=0;
end;
return k.position;
end;
local function k(F)if F.weapon~="HE Grenade"then return false;
elseif  not(F.group)then
    return false;
end;
if t:GetAttribute("Gamemode")=="Deathmatch"then return true;
end;
if t:GetAttribute("VIPFriendlyFireEnabled")==true then
    return true;
end;
local V=O:GetAttribute("Team");
if V=="Terrorists"then return F.group~="TGrenade";
end;
if V=="Counter-Terrorists"then return F.group~="CTGrenade";
end;
return false;
end;
local function F(V)return i:JSONDecode(V);
end;
local function i()local V=O:GetAttribute("Armor");
if type(V)=="number"then return A(0,V);
end;
if type(V)=="string"then local jF,hF=pcall(F,V);
if jF then
    if type(hF)=="table"then return A(0,tonumber(hF.Health)or 0);
end;
end;
end;
V=O.Character;
if V then
    return A(0,tonumber(V:GetAttribute("Armor"))or 0);
end;
return 0;
end;
local V=RaycastParams.new();
V.FilterType=Enum.RaycastFilterType.Exclude;
V.RespectCanCollide=false;
V.IgnoreWater=true;
pcall(q,V,"Default");
local function q(jF)if k(jF)then
    if typeof(jF.endpoint)~="Vector3"then return nil;
end;
else
    return nil;
end;
local k=O.Character;
if k then
    if k:IsDescendantOf(t)then
        if k:GetAttribute("Dead")==true then
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
local O=k.PrimaryPart or k:FindFirstChild("HumanoidRootPart")or k:FindFirstChild("UpperTorso");
if O then
    if not(O:IsA("BasePart"))then
        return nil;
    end;
else
    return nil;
end;
local hF=O.Position-jF.endpoint;
local bF=hF.Magnitude;
local iF=bF/(tonumber(r.Constants and r.Constants.SOURCE_TO_STUDS)or 0.0763888888888889);
if iF>350 then
    return nil;
end;
if bF>0.3 then
    local r=jF.endpoint+hF.Unit*0.2;
    local hF,YF=O.Position-r,{K,k};
    if jF.model then
        YF[3]=jF.model;
    end;
    V.FilterDescendantsInstances=YF;
    YF=t:Raycast(r,hF,V);
    if YF then
        if YF.Distance<hF.Magnitude-0.2 then
            return nil;
        end;
    end;
end;
jF=(iF-25)/140;
k,O=p(98,105*n(-(jF*jF))),i();
if O>0 then
    bF=k*0.5;
    k=if(k-bF)*0.5>O then
        k-O/0.5
    else
        bF;
    else
    end;
    k=a(k+0.5);
    if k<1 then
        return nil;
    end;
    return k;
end;
local i={};
local function O(p,a,n,r)local k=r.ring;
local V=type(k)=="table"and#k or 0;
if V<3 then
    return;
end;
local jF=v(p,r.center,k);
if not(jF)then
    return;
end;
local v=r.kind=="smoke";
local hF,bF,iF,YF=v and(o.smoke_zone_col or T)or(o.fire_zone_col or T),v and(o.smoke_zone_icon or T)or(o.fire_zone_icon or T),l(p,r.center,jF),true;
for TF=1,V,1 do
    local xF=l(p,k[TF],jF);
    if not(xF)then
        YF=false;
        break;
    end;
    i[TF]=xF;
end;
k=o.zonefill;
if YF and type(k)=="table"then for l=#i,V+1,-1 do
    i[l]=nil;
end;
k.stroke("active",i,true,hF,1.5,a,n,"base",0.92);
if iF then
    k.draw("active",iF,i,hF,a,n,p.ViewportSize);
end;
end;
k=P[r.weapon]or P[v and"Smoke Grenade"or"Molotov"];
e(p,a,n,r.center+H,k,bF,nil,T,32);
end;
local function p(a)local n=0;
for r=1,#J,1 do
    local k=J[r];
    r=k.model;
    if a>=(k.expires or 0)or r and k.modelseen and not r.Parent or r and r:GetAttribute("SimulationFinished")==true then
        y[k.id]=nil;
    else
        n+=1;
        J[n]=k;
        y[k.id]=n;
    end;
end;
for r=#J,n+1,-1 do
    J[r]=nil;
end;
n=0;
for r=1,#U,1 do
    local k=U[r];
    if a>=(k.expires or math.huge)or k.instance and not k.instance.Parent then
        z[k.key]=nil;
    else
        n+=1;
        U[n]=k;
        z[k.key]=n;
    end;
end;
for r=#U,n+1,-1 do
    U[r]=nil;
end;
for n=#f,1,-1 do
    if a-f[n].time>2.5 then
        table.remove(f,n);
    end;
end;
end;
local function a(n)if typeof(n)~="Instance"then return nil;
elseif  not(n.Parent)then
    return nil;
end;
if n:IsA("Model")then
    if n.PrimaryPart then
        return n.PrimaryPart.Position;
    end;
end;
if n:IsA("BasePart")then
    return n.Position;
end;
local r,k=pcall(n.GetPivot,n);
if r then
    if typeof(k)=="CFrame"then return k.Position;
end;
end;
return nil;
end;
local n=j.weak();
local function r(k)local H,v=k:GetAttribute("BombPlanted"),n[k];
if v then
else
    v={};
    n[k]=v;
end;
if v.raw~=H then
    v.raw=H;
    v.started=nil;
    v.duration=nil;
    if type(H)=="string"then if H~=""then local n,k=pcall(F,H);
    if n then
        if type(k)=="table"then if type(k.Time)=="number"then if type(k.TimeUntilExplode)=="number"then v.started=k.Time;
        v.duration=k.TimeUntilExplode;
    end;
end;
end;
end;
end;
end;
end;
return v.started,v.duration;
end;
local function n(k)return typeof(k)=="Instance"and k:IsDescendantOf(t)and k:GetAttribute("Defused")~=true and k:GetAttribute("Exploded")~=true and k:GetAttribute("Exploding")~=true and k:GetAttribute("BombPlanted")~=nil;
end;
local function k(H)return typeof(H)=="Instance"and H:IsDescendantOf(t)and H:GetAttribute("Weapon")=="C4";
end;
local H,F;
local function v(V)local l=a(V);
if not(l)then
    return nil;
end;
local jF,hF=r(V);
if type(jF)=="number"then if type(hF)=="number"then if hF>0 then
    V=A(jF+hF-t:GetServerTimeNow(),0);
    if V>0 then
        return l,V;
    end;
end;
end;
end;
return l,nil;
end;
local function A()if H then
    if F then
        if n(H)then
            local r=H;
            return v(r);
        end;
    elseif  k(H)then
        local r=H;
        return a(r),nil;
    end;
    H=nil;
end;
local r=Y:GetTagged("Bomb");
local V=#r;
for l=1,V,1 do
    local jF=r[l];
    if n(jF)then
        local n,l=v(jF);
        if n then
            H,F=jF,true;
            return n,l;
        end;
    end;
end;
V=Y:GetTagged("WeaponDropped");
r=#V;
for n=1,r,1 do
    local r=V[n];
    if k(r)then
        n=a(r);
        if n then
            H,F=r,false;
            return n,nil;
        end;
    end;
end;
return nil,nil;
end;
local function a()p(os.clock());
local p=u();
if p then
    local n=j.drawmask();
    local r=n and G:GetGuiInset()or Vector2.zero;
    if o.bomb_esp==true then
        local G,k=A();
        if typeof(G)=="Vector3"then C(p,n,r,G,k);
    end;
end;
if o.nade_zones==true then
    for G=1,#U,1 do
        O(p,n,r,U[G]);
    end;
end;
if o.nades_live==true then
    for G=1,#J,1 do
        local O=J[G];
        G=E(O);
        if typeof(G)=="Vector3"then local A=q(O);
        e(p,n,r,G,P[O.weapon],o.nade_icon_col or T,A and tostring(A).." dmg"or nil,o.nade_dmg_col or T,30);
    end;
end;
end;
end;
end;
w.step=function()DF,KF=0,false;
if K then
    local G=o.zonefill;
    local O=type(G)=="table";
    if O then
        G.begin("active");
    end;
    pcall(a);
    if O then
        G.finish("active");
    end;
end;
if not(pcall(_))then
    pcall(x);
end;
if not(pcall(S))then
    pcall(OF);
end;
end;
local function S()if not(K)then
    local G=t:WaitForChild("Debris",60);
    j.reclaim();
    if G then
        if not(b.alive())then
            return;
        end;
    else
        return;
    end;
    K=G;
end;
h(L.Projectile and L.Projectile.Spawn,Q);
h(L.Projectile and L.Projectile.Bounce,g);
h(L.Projectile and L.Projectile.Resolve,c);
h(L.VFX and L.VFX.CreateVoxelSmoke,I);
h(L.VFX and L.VFX.DestroyVoxelSmoke,B);
h(L.VFX and L.VFX.CreateVoxelFire,R);
h(L.VFX and L.VFX.UpdateVoxelFire,X);
h(L.VFX and L.VFX.DestroyVoxelFire,N);
b.connect(Y:GetInstanceAddedSignal("Grenade"),M);
d();
end;
b.spawn(S);
b.teardown(function()local j=o.zonefill;
if type(j)=="table"then j.clear("active");
end;
s(SF);
SF=nil;
j=tF;
for h=1,j,1 do
    s(oF[h]);
end;
tF=0;
table.clear(oF);
table.clear(GF);
table.clear(Z);
table.clear(mF);
table.clear(U);
table.clear(z);
table.clear(J);
table.clear(y);
table.clear(f);
table.clear(i);
W,DF,H=0,0,nil;
end);
return w;
end;
D.T=function()local j,h=os.clock,{hooked=false,on=false,fresh=false,broke=false,target=nil,beat=0,samples=0,still=0,ground=false,bx=0,by=0,bj=false,input_at=0};
h.engage=function(b)if not(h.on)then
    h.on=true;
    h.fresh=true;
    h.broke=false;
    h.samples=0;
    h.still=0;
    h.ground=false;
end;
h.target=b;
h.beat=j();
end;
h.release=function()h.on=false;
h.fresh=false;
h.broke=false;
h.target=nil;
h.samples=0;
h.still=0;
h.ground=false;
end;
h.active=function(j)if not(h.on)then
    return false;
end;
if j-h.beat>0.5 then
    h.release();
    return false;
end;
return true;
end;
return h;
end;
D.U=function()local j,h,b=D.load("b"),D.load("a"),D.load("h");
local K,S,o=D.load("j"),D.load("L"),D.load("o");
local t=D.load("k").slots;
local G=D.load("T");
local i=j.lp;
local Y=j.workspace;
local O=K.pose;
local T,x,p=K.grenade,K.inventory,os.clock;
local K=S.probe;
local S=Vector3.new;
local A=math.rad;
local M=math.random;
local a=math.clamp;
local B=math.atan2;
local N=math.cos;
local I,R,n,E,d,w,P,r,L,Z,X,q,U,z,J=math.sin,3.141592653589793,{["Counter-Terrorists"]=true,Terrorists=true},2,4.5,3.5,0.05,0.25,2,10,{on=false,yaw="backward",jitter=45,spin_rate=25,pitch="off",air_spin=false,air_rate=30,air_pitch="off",duck=false,duck_rate=4,man=0,auto=false,ang=90},0;
local y,f,k,g,Q=0,false,{s=0,at=0,lk=0,ch=nil},{},false;
local c=type(O)=="table"and type(O.getJoints)=="function"and type(O.applyVerticalLook)=="function";
local function H()if c then
    if z then
        pcall(O.applyVerticalLook,z,0,0);
    end;
end;
end;
local function _(s)if c then
    if not(s)then
        return nil;
    end;
else
    return nil;
end;
if J==s then
    if z then
        local F=z;
        return F;
    end;
end;
H();
z,J=nil,nil;
local F,v=pcall(O.getJoints,s);
if F then
    if type(v)=="table"then z,J=v,s;
end;
end;
s=z;
return s;
end;
local function s(F)local v,u,V,e,l=i:GetAttribute("Team"),Y:GetAttribute("Gamemode")=="Deathmatch",p(),b.all();
local b,C,W,mF,DF;
for jF=1,l,1 do
    local l=e[jF];
    if l~=i then
        jF=l:GetAttribute("Team");
        if u or v~=nil and jF~=nil and n[v]and n[jF]and v~=jF then
            local n,v,u=l.Character;
            local e=false;
            if n then
                if n:GetAttribute("Dead")~=true then
                    if n:IsDescendantOf(Y)then
                        if n:GetAttribute("ClientCharacterPresentationVisible")~=false then
                            local Y=n:FindFirstChild("HumanoidRootPart");
                            if Y then
                                local jF,hF=n:FindFirstChild("Head"),Y.Position;
                                u=jF and jF.Position or hF+S(0,1.8,0);
                                jF=true;
                                v,e=hF,jF;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                else
                end;
            else
            end;
            local Y=mF;
            if v then
                mF=u;
            else
                local jF=t[l];
                local t=jF and jF.mode=="est"and jF.cerr<=Z and V-jF.at<=L and jF.cur;
                if t then
                    local L=jF.ghost;
                    local Z=L and L.parts.Head;
                    mF=Z and Z.Position or t+S(0,1.8,0);
                    v=t;
                else
                    mF=u;
                end;
            end;
            if v then
                local t=(v-F).Magnitude;
                if(if b then
                    e and not C
                else
                    not b)or e==C and t<b then
                        b,C,W,DF=t,e,v,e and n or nil;
                    else
                        mF=Y;
                    end;
                else
                    mF=Y;
                end;
            else
            end;
        else
        end;
    end;
    return W,mF,DF;
end;
local function b(t,Y)if Q then
    return o.clear(t,Y);
end;
return K(t,Y-t,nil,g).instance==nil;
end;
local function K(t,Y,n)Q=o.sync();
if n then
    local o=b(n,t-Y*E);
    if o~=b(n,t+Y*E)then
        return o and 1 or-1;
    end;
    if o then
        return 0;
    end;
    o=b(n,t-Y*d);
    if o~=b(n,t+Y*d)then
        return o and 1 or-1;
    end;
end;
n=not b(t,t-Y*w);
if n~=not b(t,t+Y*w)then
    return n and-1 or 1;
end;
return nil;
end;
local function b(o,t,Y,n,E)local d=p();
if k.ch~=o then
    k.ch=o;
    k.s=0;
    k.at=0;
    k.lk=0;
end;
if d<k.at then
    return k.s;
end;
k.at=d+P;
g[1]=o;
g[2]=E;
local E,w=t.Position,o and(o:FindFirstChild("Head"));
t=S(E.X,w and w.Position.Y or E.Y+1.8,E.Z);
o,w=pcall(K,t,S(-N(Y),0,I(Y)),n);
if o then
    if w~=nil then
        if w~=k.s then
            if k.s==0 then
                k.s,k.lk=w,d+r;
            elseif  d>=k.lk then
                k.s,k.lk=w,d+r;
            end;
        end;
    end;
end;
return k.s;
end;
local function K()if p()<y then
    return true;
elseif  G.on then
    return true;
end;
return i:GetAttribute("IsDefusingBomb")==true or i:GetAttribute("IsLocallyDefusingBomb")==true;
end;
if type(T)=="table"then if type(rawget(T,"Throw"))=="function"then h.field(T,"Throw",function(S)local function o(t,...)if X.on then
    y=p()+1.25;
end;
return S(t,...);
end;
return o;
end);
end;
end;
if type(x)=="table"then if type(rawget(x,"PredictGrenadeThrow"))=="function"then h.field(x,"PredictGrenadeThrow",function(S)local function o(...)local t=S(...);
if t==true then
    if X.on then
        y=p()+0.35;
    end;
end;
return t;
end;
return o;
end);
end;
end;
j={cfg=X,reset=function()q,U=0,nil;
k.s=0;
k.at=0;
k.lk=0;
end,relax=function()H();
end,apply=function(S,o)if not(X.on)then
    return;
end;
if K()then
    if not(f)then
        f=true;
        H();
    end;
    return;
end;
f=false;
local K,t,G=tonumber(o.LookYaw)or 0,tonumber(o.VerticalLook)or 0,S and S.MovementState;
local i=G and G.OnGround==false and X.air_spin==true;
local Y,T=i and X.air_pitch or X.pitch;
if i then
    G=q;
    q=G+A(tonumber(X.air_rate)or 30);
    T=K+q;
else
    local x=U;
    if x~=X.yaw then
        q=0;
        U=X.yaw;
    end;
    local p,n,E,d=X.yaw,X.man,K+R,S and S.HumanoidRootPart;
    if d and(n~=0 or X.auto or p=="backward"or p=="jitter")then
        x=d.Position;
        local R,w,P=s(x);
        if R then
            local r=R-x;
            E=B(r.X,r.Z);
        else
        end;
        n=if n==0 then
            if X.auto then
                b(S.Character,d,E,w,P)
            else
                n
            else
                n;
            else
            end;
            if n~=0 then
                T=E+A(tonumber(X.ang)or 90)*(Y=="up"and-n or n);
            else
                if p=="spin"then x=q;
                q=x+A(tonumber(X.spin_rate)or 25);
                T=K+q;
            else
                T=if p=="backward"then E
            else
                if p=="jitter"then E
            else
                K;
            end;
        end;
        T=if p=="jitter"then T+A((M()*2-1)*(tonumber(X.jitter)or 0))
    else
        T;
    end;
    i=Y~="off";
    t=a(if Y=="down"then-1
else
    if Y=="up"then 1
else
    if Y=="jitter"then M()*2-1
else
    t,-1,1);
    o.LookYaw=T;
    o.VerticalLook=t;
    if typeof(o.Move)=="Vector2"then G=T-K;
    if math.abs(G)>1.0E-6 then
        local b,T,x=N(G),I(G),o.Move;
        o.Move=Vector2.new(x.X*b-x.Y*T,x.X*T+x.Y*b);
    end;
end;
if X.duck then
    K,Y=1/(2*a(tonumber(X.duck_rate)or 4,1,12)),tonumber(o.Buttons)or 0;
    if math.floor(os.clock()/K)%2==1 then
        o.Buttons=bit32.bor(Y,2);
    else
        o.Buttons=bit32.band(Y,bit32.bnot(2));
    end;
end;
if i then
    if c then
        if S then
            if S.Character then
                K=_(S.Character);
                if K then
                    pcall(O.applyVerticalLook,K,t,0);
                end;
            end;
        end;
    end;
end;
end,unload=function()X.on=false;
y,f=0,false;
H();
z,J=nil,nil;
k.ch=nil;
table.clear(g);
end
};
h.teardown(j.unload);
return j;
end;
D.V=function()local j={weapon=nil,cframe=nil,yaw=0,pitch=0,expires=0,cmd_samples=0};
j.cmd_active=function(h)h=h or os.clock();
if j.cmd_samples<=0 then
    return false;
elseif  h>j.expires then
    return false;
end;
if type(j.yaw)~="number"then return false;
elseif  type(j.pitch)~="number"then return false;
end;
return true;
end;
j.cmd_consume=function()if j.cmd_samples>0 then
    j.cmd_samples=j.cmd_samples-1;
end;
end;
j.clear=function()j.weapon=nil;
j.cframe=nil;
j.yaw=0;
j.pitch=0;
j.expires=0;
j.cmd_samples=0;
end;
return j;
end;
D.W=function()local j,h,b,K=D.load("b"),D.load("a"),D.load("j"),D.load("U");
local S=D.load("V");
local o=D.load("T");
local t,G,i=j.lp,j.storage,math.clamp;
local Y=math.floor;
local O=math.sqrt;
local T=math.abs;
local x=math.cos;
local p,A=math.sin,3.141592653589793;
local M=math.atan2;
local a=bit32.bor;
local B=bit32.band;
local N,I,R,n,E,d,w=bit32.bnot,{bhop=false,strafe=false,edge_jump=false,jump_bug=false,edge_bug=false,slow_walk=false,pixel_surf=false};
local P,r,L,Z,X,q,U=false;
do
    local z=G:FindFirstChild("MovementV2");
    if z then
        local J,y,f,k,g,Q=pcall(function()return require(z.Simulation),require(z.Simulation.State),require(z.Simulation.RuntimeSettings),require(z.Serial),require(z.Buttons);
    end);
    if J and type(y)=="table"then if type(y.step)=="function"then if type(f)=="table"then if type(k)=="table"then if type(g)=="table"then if type(Q)=="table"then local z=true;
    R,n,E,d,w,P=y,f,k,g,Q,z;
else
end;
else
end;
else
end;
else
end;
else
end;
else
end;
else
end;
r,L,Z,X,q,U=R,n,E,d,w,P;
end;
local R=q and q.Jump or 1;
local n=q and q.Duck or 2;
local E,d,w=q and q.Walk or 4,{char=nil,runtime=nil,bug_pending=false,hz=nil,config=nil,strafe_yaw=nil,strafe_side=1,capture=false,world=nil,world_tick=nil,world_owner=nil},{mode=nil,normal=nil,duck=false,wide=false,ticks=0,check=0,away=0,rest=0,jump=false,air=false};
local P=math.round;
local z=math.max;
local J=math.log;
local y,f,k,g=math.exp,6.283185307179586,{1,0.5,0},{};
for Q=0,7,1 do
    G=Q*A/4;
    g[Q+1]=Vector3.new(x(G),0,p(G));
end;
local Q={};
m:rH(Q,0,Vector2.zero);
for c=0,15,1 do
    j=c*A/8;
    Q[#Q+1]=Vector2.new(x(j),p(j));
end;
local c,H={},{};
G=b.mv_runtime;
if type(G)=="table"then if type(rawget(G,"advance"))=="function"then h.field(G,"advance",function(_)return function(s,...)d.runtime=s;
return _(s,...);
end;
end);
end;
end;
if type(G)=="table"then if type(rawget(G,"_composeWorld"))=="function"then j=h.field(G,"_composeWorld",function(_)return function(s,F,...)local v,u=_(s,F,...);
if v~=nil then
    d.world=v;
    d.world_tick=F;
    d.world_owner=s;
end;
return v,u;
end;
end);
d.capture=rawget(G,"_composeWorld")~=j;
h.teardown(function()d.capture=false;
d.world=nil;
d.world_tick=nil;
d.world_owner=nil;
end);
end;
end;
local function _(s,F,v)if q then
    if type(q.with)=="function"then return q.with(s,F,v);
end;
end;
if v then
    return a(s,F);
end;
return B(s,N(F));
end;
local function q(s)local F=d.runtime;
if type(F)~="table"then return nil;
end;
if rawget(F,"_started")~=true then
    return nil;
end;
if type(s)=="table"then local v=rawget(F,"_mapping");
if type(v)~="table"then return nil;
elseif  v.Generation~=s.Generation then
    return nil;
end;
end;
return F;
end;
local function s(F)local v=type(F)=="table"and tonumber(F.SimulationHz)or nil;
if not(v)then
    return nil;
end;
if d.hz==v then
    if d.config then
        return d.config;
    end;
end;
local F,u=pcall(Z.getMovementConfig,v);
if F then
    if type(u)~="table"then return nil;
end;
else
    return nil;
end;
d.hz=v;
d.config=u;
return u;
end;
local function Z(F,v)if U then
    if type(F)~="table"then return nil;
elseif  type(v)~="table"then return nil;
elseif  type(F.Support)~="table"then return nil;
end;
else
    return nil;
end;
local U=tonumber(F.ServerTick);
if not(U)then
    return nil;
end;
local u=q(F.Mapping);
if not(u)then
    return nil;
end;
local q=rawget(u,"_commandStream");
if type(q)~="table"then return nil;
end;
local V=d.world_owner==u and d.world_tick==U and d.world or nil;
if V then
else
    if d.capture then
    else
        local e=rawget(u,"_timeline");
        if type(e)~="table"then return nil;
    end;
    local l,C=pcall(e.resolve,e,U);
    if l then
        if type(C)~="table"then return nil;
    end;
else
    return nil;
end;
l,e=pcall(u._composeWorld,u,U,C.Revision,nil,v);
V=l and e or nil;
end;
end;
if type(V)~="table"then return nil;
elseif  type(V.Composed)~="table"then return nil;
elseif  type(V.Composed.Query)~="table"then return nil;
end;
U=s(F.Mapping);
if not U then
    return nil;
end;
local s,e=pcall(q.lastSampledCommandNumber,q);
if not(s)then
    return nil;
end;
q,s=pcall(X.addUInt32,e or 4294967295,1);
if not q then
    return nil;
end;
return{runtime=u,state=v,support=F.Support,world=V,config=U,step=i(tonumber(F.StepSeconds)or 0.015625,0.001,0.05),number=s};
end;
local function X(q)local U,s=pcall(L.clone,q.state);
if U then
    if type(s)~="table"then return nil;
end;
else
    return nil;
end;
local U,F=pcall(L.cloneSupport,q.support);
if U then
    if type(F)~="table"then return nil;
end;
else
    return nil;
end;
return s,F;
end;
local function L(q)local U=P(q%f/f*65536)%65536/65536*f;
if U>=A then
    return U-f;
end;
return U;
end;
local function A(q,U,f,s,F,v,u,V)local e,l=pcall(q.runtime._resolveSupportMotion,q.runtime,q.world,U,f);
if not(e)then
    return nil;
end;
local e,C,W,mF=pcall(r.step,U,f,{CommandNumber=s,Move=Vector2.new(P(i(F.X,-1,1)*127)/127,P(i(F.Y,-1,1)*127)/127),LookYaw=L(v),VerticalLook=P(i(u,-1,1)*127)/127,Buttons=V},q.step,q.world.Composed.Query,l,q.config,nil);
if e then
    if type(C)~="table"then return nil;
elseif  type(W)~="table"then return nil;
elseif  type(mF)~="table"then return nil;
end;
else
    return nil;
end;
return C,W,mF;
end;
local function P(r,L,q,U,f)local s,F=X(r);
if not(s)then
    return nil;
end;
return A(r,s,F,r.number,L,q,U,f);
end;
local function A(r,L,X,q)if q.Landed then
    return false;
elseif  q.StartSolid then
    return false;
elseif  L.OnGround==true then
    return false;
elseif  X.OnGround==true then
    return false;
end;
local U,f=L.Velocity,X.Velocity;
if typeof(U)~="Vector3"then return false;
elseif  typeof(f)~="Vector3"then return false;
elseif  U.Y>=-4 then
    return false;
end;
q=T(tonumber(r.config.Gravity)or 60);
local s=math.max(1.25,q*r.step*1.35);
if T(f.Y)>s then
    return false;
elseif  f.Y<=U.Y+4 then
    return false;
end;
return X.Position.Y<=L.Position.Y+0.05;
end;
local function r(L,X,q,U,f)local s=_(_(f,R,false),n,false);
local F,v,v=P(L,X,q,U,s);
if not(F)then
    return nil;
end;
if A(L,L.state,F,v)then
    return X,false;
end;
if not(v.Landed)then
    return nil;
end;
f=#Q+1;
for u=0,#Q,1 do
    F=u+1;
    c[F]=u;
    H[F]=((u==0 and X or Q[u])-X).Magnitude;
end;
for u=2,f,1 do
    local V,e,l=c[u],H[u],u-1;
    while l>=1 and H[l]>e do
        c[l+1]=c[l];
        H[l+1]=H[l];
        l-=1;
    end;
    c[l+1]=V;
    H[l+1]=e;
end;
local u,V,e;
for l=0,1,1 do
    v=l==1;
    local C,W=v and 0.25 or 0,_(s,n,v);
    for s=1,f,1 do
        F=c[s];
        if l~=0 or F~=0 then
            local f=H[s]+C;
            if u then
                if f>=u then
                    break;
                end;
            end;
            local c=F==0 and X or Q[F];
            local X,Q,Q=P(L,c,q,U,W);
            if X then
                if A(L,L.state,X,Q)then
                    u,V,e=f,c,v;
                    break;
                end;
            end;
        end;
    end;
end;
return V,e;
end;
local function A(L,X)local q,U=p(X),x(X);
local f,Q=U*L.X+q*L.Y,-q*L.X+U*L.Y;
X=f*f+Q*Q;
if X>1 then
    U=1/O(X);
    f,Q=f*U,Q*U;
else
end;
return Vector3.new(f,0,Q);
end;
local function O(L,X)local q,U=p(X),x(X);
return Vector2.new(U*L.X-q*L.Z,q*L.X+U*L.Z);
end;
local function L(X,q,U,f)local Q=Vector3.new(U.X,0,U.Z);
local c,H=Q.Magnitude,d.strafe_yaw;
d.strafe_yaw=q;
if c<=0.05 then
    if X.Magnitude>0.001 then
        return X.Magnitude>1 and X.Unit or X;
    end;
    U=d.strafe_side or 1;
    d.strafe_side=U;
    return Vector2.new(U,0);
end;
U=Q/c;
Q=Vector3.new(U.Z,0,-U.X);
c=A(X,q):Dot(Q);
X=nil;
if T(c)>0.01 then
    X=c>0 and 1 or-1;
else
    if H~=nil then
        U=math.atan2(p(q-H),x(q-H));
        X=if T(U)>1.0E-4 then
            U>0 and 1 or-1
        else
            X;
        else
        end;
    end;
    if X then
    else
        U=tonumber(f);
        X=if U then
            Y(U)%2==0 and 1 or-1
        else
            -(d.strafe_side or 1);
        end;
        d.strafe_side=X;
        return O(Q*X,q);
    end;
    local function Y(X)if typeof(X)~="Vector3"then return nil;
elseif  T(X.Y)>=0.7 then
    return nil;
end;
local q=Vector3.new(X.X,0,X.Z);
if q.Magnitude<0.3 then
    return nil;
end;
return q.Unit;
end;
local function X(q)return q.Stance=="Ducking"and"Ducking"or"Standing";
end;
local function q(U,f)local Q=f=="Ducking"and U.PlayerSizeDucking or U.PlayerSizeStanding;
return typeof(Q)=="Vector3"and Q.X*0.5 or 1.2;
end;
local function U(f,Q)local c=Q=="Ducking"and f.PlayerSizeDucking or f.PlayerSizeStanding;
return typeof(c)=="Vector3"and c.Y*0.5 or 2.7;
end;
local function f(Q,c)return c.Position.Y-U(Q,X(c));
end;
local function Q(c)local H,s=c.PlayerSizeStanding,c.PlayerSizeDucking;
if typeof(H)~="Vector3"then return 0.27;
elseif  typeof(s)~="Vector3"then return 0.27;
end;
return(H.Y-s.Y)*(tonumber(c.DuckJumpOriginShiftFraction)or 0.2);
end;
local function c(H)local s=tonumber(H.DuckAmount);
if s then
    if s>=0.999 then
        return true;
    end;
end;
s=tonumber(H.DuckCooldownSeconds);
if s then
    if s>0 then
        local s=tonumber(H.DuckAmount);
        if s then
            if s<=0.75 then
                return false;
            end;
        else
            return false;
        end;
    end;
end;
return(tonumber(H.DuckSpeed)or 8)>=3.5;
end;
local function H(s,F,v,u)local V,e=pcall(s.Sweep,s,F,v,u,nil,1,1);
if V then
    if type(e)=="table"then return e;
end;
end;
return nil;
end;
local function s(F,v,u,V)local e,l=pcall(F.FindGround,F,v,u,V,1);
if e then
    if type(l)=="table"then return l;
end;
end;
return nil;
end;
local function F(v,u,V)local e,l=pcall(v.IsClear,v,u,V,1);
return e and l==true;
end;
local function v(u,V)if V<=0 then
    return 0;
end;
local e=z(tonumber(u.Friction)or 5.2,0.1);
local l=(tonumber(u.GroundAccelerate)or 5.5)*z(tonumber(u.DefaultBaseMoveSpeed)or 18.75,1)/e;
u=J(1+V/l)/e;
return(V+l)/e*(1-y(-e*u))-l*u;
end;
local function J(y,u,V,e,l)local C=u-Vector3.new(0,0.5,0);
u=C+V*(e*2+0.35);
if not(F(y,u,l))then
    return V;
end;
e=H(y,u,C,l);
if e then
    if not(e.StartSolid)then
        C=tonumber(e.Fraction);
        if C then
            if C<1 then
                u=Y(e.Normal);
                if u then
                    if u:Dot(V)>0.5 then
                        return u;
                    end;
                end;
            end;
        end;
    end;
end;
return V;
end;
local function y(u)return(tonumber(u.MaxStepHeight)or 1.35)+0.15;
end;
local function u(V,e,l,C)return F(V,e,l)and s(V,e,l,C)==nil;
end;
local function V(e,l,C)return s(e,l,C,1.5)~=nil;
end;
local function e(l)w.mode=nil;
w.normal=nil;
w.duck=false;
w.wide=false;
w.ticks=0;
w.check=0;
w.away=0;
if l then
    w.rest=10;
end;
end;
local function l(C,W)local mF,DF,jF,hF=C.world.Composed.Query,C.config,X(W),W.Position;
local bF,KF,SF=q(DF,jF),y(DF),w.mode=="catch"and w.normal or nil;
e(false);
SF=SF and(if u(mF,hF+SF*(bF*2+0.6),jF,KF)then
    SF
else
    nil);
    if SF then
    else
        C,DF=bF*2+0.35,Vector3.zero;
        for oF=1,#g,1 do
            W=g[oF];
            DF=if u(mF,hF+W*C,jF,KF)then
                DF+W
            else
                DF;
            end;
            SF=if DF.Magnitude>0.3 then
                J(mF,hF,DF.Unit,bF,jF)
            else
                SF;
            end;
            if not(SF)then
                return;
            end;
            w.mode="ride";
            w.normal=SF;
            w.wide=not u(mF,hF-SF*(bF*2+0.35),jF,KF);
        end;
        local function J(C,W,mF,DF,jF,hF,bF)local KF,SF,oF=C.world.Composed.Query,C.config,w.normal;
        local tF,GF=Vector3.new(-oF.Z,0,oF.X),A(mF,DF);
        mF=GF:Dot(oF);
        if mF>0.7 then
            w.away=w.away+1;
            if w.away>=30 then
                e(true);
                return nil;
            end;
        else
            w.away=0;
        end;
        local iF=X(W);
        w.check=w.check+1;
        if w.check>=8 then
            w.check=0;
            if not(u(KF,W.Position+oF*(q(SF,iF)*2+0.6),iF,y(SF)))then
                e(false);
                return nil;
            end;
        end;
        local y,u,YF,OF,TF=_(_(hF,R,false),n,false),GF:Dot(tF),bF:Dot(oF),bF:Dot(tF),false;
        GF=v(SF,T(OF))+0.45;
        if T(OF)>0.5 and not V(KF,W.Position+tF*(OF>0 and GF or-GF),iF)then
            u,TF=OF>0 and-1 or 1,true;
        else
            if T(u)>0.05 and(u*OF<=0 or T(OF)<=0.5)then
                if V(KF,W.Position+tF*(u>0 and GF or-GF),iF)then
                else
                    bF,hF=true,0;
                    u,TF=hF,bF;
                end;
            else
            end;
        end;
        bF=if w.wide then
            z(YF,0)*0.9+z(-mF,0)
        else
            YF*0.9;
            for OF=1,3,1 do
                iF=if OF==1 then
                    tF*u-oF*i(bF,-1,1)
                else
                    if OF==2 then
                        tF*(u*0.5)-oF*(YF>=0 and 1 or-1)
                    else
                        Vector3.zero;
                        iF=if iF.Magnitude>1 then
                            iF.Unit
                        else
                            iF;
                            mF=iF.Magnitude>0.01 and O(iF,DF)or Vector2.zero;
                            if OF==1 then
                                if not(TF)then
                                    if YF<=0 then
                                        if iF:Dot(oF)<=0 then
                                            return mF;
                                        end;
                                    end;
                                end;
                            end;
                            W=P(C,mF,DF,jF,y);
                            if W then
                                if W.OnGround==true then
                                    hF=W.Velocity;
                                    GF=hF.X*oF.X+hF.Z*oF.Z;
                                    if GF<=0.35 then
                                        return mF;
                                    elseif  V(KF,W.Position+oF*v(SF,GF),X(W))then
                                        return mF;
                                    end;
                                end;
                            end;
                        end;
                        e(true);
                        return nil;
                    end;
                    local function y(v,u,V,C)local W=Vector3.new(V.X,0,V.Z);
                    local mF,DF,jF,hF=W.Magnitude>1 and W.Unit or nil,v.world.Composed.Query,X(u),u.Position;
                    V=if mF then
                        C+mF*0.6
                    else
                        C;
                        if V.Magnitude<0.15 then
                            return nil;
                        end;
                        W=Y(u.WallNormal);
                        u,C=W and-V.Unit:Dot(W)or nil,W;
                        for bF=1,#g,1 do
                            mF=g[bF];
                            if V:Dot(mF)>0.15 then
                                v=H(DF,hF,hF+mF*2.6,jF);
                                if v then
                                    if v.AllSolid then
                                    else
                                        bF=tonumber(v.Fraction);
                                        if bF then
                                            if bF<1 then
                                                W=Y(v.Normal);
                                                if W then
                                                    local Y=-V.Unit:Dot(W);
                                                    if Y>0.25 then
                                                        if u then
                                                            if Y>u then
                                                                u,C=Y,W;
                                                            else
                                                            end;
                                                        else
                                                            u,C=Y,W;
                                                        end;
                                                    else
                                                    end;
                                                else
                                                end;
                                            else
                                            end;
                                        else
                                        end;
                                    end;
                                else
                                end;
                            else
                            end;
                        end;
                        return C;
                    end;
                    local function Y(g,H,v,u)local V,C,W,mF=g.world.Composed.Query,g.config,H.Position,X(H);
                    local X,DF=f(C,H),T(tonumber(C.Gravity)or 60);
                    local f,jF,hF,bF,KF=u.Y>0 and u.Y*u.Y/(2*DF)or 0,z(0,tonumber(C.AutoJumpLedgeAssistHeight)or 0),U(C,mF),(tonumber(H.DuckAmount)or 0)>=0.999,0;
                    if bF then
                    else
                        KF=Q(C);
                        KF=if mF~="Ducking"then KF+(C.PlayerSizeStanding.Y-C.PlayerSizeDucking.Y)*0.5
                    else
                        KF;
                    end;
                    g=s(V,W,mF,14);
                    DF,u=g and g.Position.Y-hF or X-14,X+f;
                    f,g=u+jF;
                    for U=1,3,1 do
                        X=W-v*(U==1 and 0.1 or U==2 and 0.4 or q(C,mF)+0.2);
                        for q=1,#k,1 do
                            jF=f+KF*k[q]+0.2;
                            U=Vector3.new(X.X,jF+hF,X.Z);
                            if F(V,U,mF)then
                                q=s(V,U,mF,jF-DF+14);
                                if q then
                                    g=q.Position.Y-hF;
                                    break;
                                end;
                            end;
                        end;
                        if g then
                            break;
                        end;
                    end;
                    if g then
                        if g<=DF+0.6 then
                            return nil;
                        end;
                    else
                        return nil;
                    end;
                    if g<=u-0.2 then
                        return bF;
                    end;
                    if KF>0 then
                        if g<=f+KF then
                            if c(H)then
                                return true;
                            end;
                        end;
                    end;
                    if g<=f then
                        return bF;
                    end;
                    return nil;
                end;
                local function X(q,U,z,f,k,g)local Q,c=A(z,f),w.mode=="catch"and w.normal or nil;
                if c then
                    w.ticks=w.ticks+1;
                    if w.ticks>40 then
                        e(false);
                        c=nil;
                    else
                        if Q:Dot(c)>0.7 then
                            e(false);
                            c=nil;
                        else
                        end;
                    end;
                else
                end;
                z=c;
                if not z then
                    c=y(q,U,k,Q);
                    if not(c)then
                        return nil;
                    end;
                    local A=Y(q,U,c,k);
                    if A==nil then
                        return nil;
                    end;
                    w.mode="catch";
                    w.normal=c;
                    w.duck=A;
                    w.ticks=0;
                    w.check=0;
                    return O(-c,f),A or g;
                end;
                w.check=w.check+1;
                if w.check>=3 then
                    w.check=0;
                    Q=Y(q,U,z,k);
                    if Q==nil then
                        e(false);
                        return nil;
                    end;
                    if Q then
                        w.duck=true;
                    end;
                end;
                return O(-z,f),w.duck or g;
            end;
            local function Y(A,q,U,z,y,f,k,g,Q,c,H)if g then
                if H then
                    e(true);
                    return nil;
                end;
                if Q or w.mode=="catch"then if w.rest>0 then
                    e(false);
                    return nil;
                elseif  c then
                    e(false);
                    return nil;
                end;
                l(A,q);
            end;
            if w.mode~="ride"then return nil;
        end;
        local g=J(A,q,U,z,y,f,k);
        if g then
            return g,false;
        end;
        return nil;
    end;
    if w.mode=="ride"then e(false);
end;
if w.rest>0 then
    return nil;
end;
return X(A,q,U,z,k,B(f,n)~=0);
end;
local function A(X)d.char=X;
d.bug_pending=false;
d.hz=nil;
d.config=nil;
d.strafe_yaw=nil;
d.strafe_side=1;
w.mode=nil;
w.normal=nil;
w.duck=false;
w.wide=false;
w.ticks=0;
w.check=0;
w.away=0;
w.rest=0;
w.jump=false;
w.air=false;
end;
local function X(q,U,z)local J=U and U.State or q and q.MovementState;
if type(J)~="table"then return nil;
end;
local y=q and q.Character;
if d.char~=y then
    A(y);
end;
local f,k,g,Q,c,H,s,F,v=tonumber(z.Buttons)or 0,typeof(z.Move)=="Vector2"and z.Move or Vector2.zero,tonumber(z.LookYaw)or tonumber(J.LookYaw)or 0,tonumber(z.VerticalLook)or tonumber(J.VerticalLook)or 0,typeof(J.Velocity)=="Vector3"and J.Velocity or q and q.GlobalVelocity or Vector3.zero,J.OnGround==true,J.MovementMode==nil or J.MovementMode=="Walking";
y=false;
if not(I.jump_bug)then
    d.bug_pending=false;
end;
if s and I.strafe then
    if H then
        d.strafe_yaw=nil;
    end;
else
    d.strafe_yaw=nil;
end;
local u=B(f,R)~=0;
local V,l=u and not w.jump,w.air and H;
w.jump=u;
local C=not H;
w.air=C;
local W=I.pixel_surf and s;
if W then
    if w.rest>0 then
        w.rest=w.rest-1;
    end;
elseif  w.mode~=nil then
    e(false);
end;
local w=if s and I.bhop then
    if q then
        if q.JumpInputDown then
            H
        else
            nil
        else
            nil
        else
            nil;
            if d.bug_pending then
                d.bug_pending=false;
                if I.jump_bug then
                    if s then
                        if H then
                            local e,mF,DF=true,false,true;
                            w,F,y=e,mF,DF;
                        else
                        end;
                    else
                    end;
                else
                end;
            else
            end;
            q=s and(W or I.edge_jump and H or(if H then
                C
            else
                I.jump_bug or I.edge_bug))and Z(U,J)or nil;
                if q and not y then
                    if W then
                        local e,mF=Y(q,J,k,g,Q,f,c,H,l,u,V);
                        if e then
                            local Y,DF,jF=false,mF==true,true;
                            w,F,v,y=Y,DF,e,jF;
                        else
                        end;
                    else
                    end;
                else
                end;
                if q and not y then
                    if I.edge_jump then
                        if H then
                            V,u,J=P(q,k,g,Q,_(f,R,false));
                            w=if V and J.LeftGround then
                                if J.Jumped then
                                    w
                                else
                                    if V.OnGround~=true then
                                        true
                                    else
                                        w
                                    else
                                        w;
                                    else
                                    end;
                                else
                                end;
                            else
                            end;
                            if q and not y and I.edge_bug and C then
                                if c.Y<-4 then
                                    W=if w~=nil then
                                        (_(f,R,w))
                                    else
                                        f;
                                        W=if F~=nil then
                                            (_(W,n,F))
                                        else
                                            W;
                                            l,J=r(q,k,g,Q,W);
                                            if typeof(l)=="Vector2"then local Y,r,u=false,J==true,true;
                                            w,F,v,y=Y,r,l,u;
                                        else
                                        end;
                                    else
                                    end;
                                else
                                end;
                                if q and not y and I.jump_bug and C then
                                    if c.Y<-4 then
                                        l=_(_(f,R,false),n,true);
                                        V,J,W=P(q,k,g,Q,l);
                                        if V then
                                            if W.Landed then
                                                d.bug_pending=true;
                                                local Y,d,r=false,true,true;
                                                w,F,y=Y,d,r;
                                            else
                                            end;
                                        else
                                        end;
                                    else
                                    end;
                                else
                                end;
                                v=if(if y then
                                    not y
                                else
                                    s)and I.strafe then
                                        if H then
                                            v
                                        else
                                            L(k,g,c,U and U.ServerTick)
                                        else
                                            v;
                                            if typeof(v)=="Vector2"then z.Move=v;
                                        end;
                                        f=if w~=nil then
                                            (_(f,R,w))
                                        else
                                            f;
                                            f=if F~=nil then
                                                (_(f,n,F))
                                            else
                                                f;
                                                z.Buttons=if I.slow_walk and s then
                                                    if H then
                                                        _(f,E,true)
                                                    else
                                                        f
                                                    else
                                                        f;
                                                        return F;
                                                    end;
                                                    local function Y(n,E,d)if typeof(n.Move)~="Vector2"then return;
                                                end;
                                                local w=E-d;
                                                if T(w)<=1.0E-6 then
                                                    return;
                                                end;
                                                local T,E,d=x(w),p(w),n.Move;
                                                n.Move=Vector2.new(d.X*T-d.Y*E,d.X*E+d.Y*T);
                                            end;
                                            local function T(x)if x>0.1 then
                                                return 1;
                                            elseif  x<-0.1 then
                                                return-1;
                                            end;
                                            return 0;
                                        end;
                                        local function x(p)if typeof(p)~="Vector3"then return 0;
                                    end;
                                    return Vector3.new(p.X,0,p.Z).Magnitude;
                                end;
                                local function p(n)local E=n.CameraPart;
                                if typeof(E)=="Instance"then if E:IsA("BasePart")then
                                    if E.Parent then
                                        return E.Position;
                                    end;
                                end;
                            end;
                            E=n.HumanoidRootPart;
                            if typeof(E)=="Instance"then if E:IsA("BasePart")then
                                if E.Parent then
                                    return E.Position+Vector3.new(0,2,0);
                                end;
                            end;
                        end;
                        return nil;
                    end;
                    local function n(E,d,w,r,L)local q=d.Velocity;
                    if typeof(q)~="Vector3"then return Vector2.zero;
                elseif  d.OnGround~=true then
                    return Vector2.zero;
                end;
                local U=Vector3.new(q.X,0,q.Z);
                q=U.Magnitude;
                if q<0.05 then
                    return Vector2.zero;
                end;
                local z,J=O(-U/q,w),Z(E,d);
                if J then
                    U,E=P(J,Vector2.zero,w,r,L),P(J,z,w,r,L);
                    if U then
                        if E then
                            if x(E.Velocity)<x(U.Velocity)then
                                return z;
                            end;
                            return Vector2.zero;
                        end;
                    end;
                end;
                if q>2.5 then
                    return z;
                end;
                return Vector2.zero;
            end;
            local function O(E,d,w,P,r,L)local Z=os.clock();
            if P.Magnitude>0.1 then
                o.input_at=Z;
            elseif  r then
                o.input_at=Z;
            end;
            if E then
                if o.broke then
                    return;
                elseif  not(o.active(Z))then
                    return;
                end;
            else
                return;
            end;
            local q,U=T(P.X),T(P.Y);
            if o.fresh then
                o.fresh=false;
                o.bx=q;
                o.by=U;
                o.bj=r;
            elseif  q~=0 and q~=o.bx or U~=0 and U~=o.by then
                o.broke=true;
                return;
            elseif  r then
                if not(o.bj)then
                    o.broke=true;
                    return;
                end;
            end;
            if q~=o.bx then
                o.bx=0;
            end;
            if U~=o.by then
                o.by=0;
            end;
            if not(r)then
                o.bj=false;
            end;
            U=d and d.State or E.MovementState;
            if type(U)~="table"then return;
        end;
        q,r=tonumber(w.LookYaw)or tonumber(U.LookYaw)or 0,tonumber(w.VerticalLook)or 0;
        if L then
            o.samples=0;
        else
            Z,P=p(E),o.target;
            if Z then
                if typeof(P)=="Vector3"then local T=P-Z;
                local p=T.Magnitude;
                if p>0.05 then
                    local E=T/p;
                    local T,p=M(-E.X,-E.Z),i(E.Y,-0.98,0.98);
                    w.LookYaw=T;
                    w.VerticalLook=p;
                    o.samples=o.samples+1;
                    q,r=T,p;
                else
                end;
            else
            end;
        else
        end;
    end;
    P=_(tonumber(w.Buttons)or 0,R,false);
    w.Buttons=P;
    w.Move=n(d,U,q,r,P);
    o.ground=U.OnGround==true;
    if o.ground then
        if x(U.Velocity)<=0.25 then
            o.still=o.still+1;
        else
            o.still=0;
        end;
    else
        o.still=0;
    end;
end;
j,G={cfg=I},b.character;
if type(G)=="table"then if type(G.SampleInput)=="function"then b=h.field(G,"SampleInput",function(i)return function(T,x)local p=i(T,x);
if type(p)~="table"then return p;
end;
local i,M,I=typeof(p.Move)=="Vector2"and p.Move or Vector2.zero,T~=nil and T.JumpInputDown==true,X(T,x,p);
K.apply(T,p);
if I~=nil then
    local K=tonumber(p.Buttons)or 0;
    if I then
        p.Buttons=a(K,2);
    else
        p.Buttons=B(K,N(2));
    end;
end;
I=false;
if S.cmd_samples>0 then
    if os.clock()<=S.expires then
        local K=tonumber(p.LookYaw)or S.yaw;
        p.LookYaw=S.yaw;
        p.VerticalLook=S.pitch;
        Y(p,S.yaw,K);
        S.cmd_samples=S.cmd_samples-1;
        if S.cmd_samples<=0 then
            S.expires=0;
        end;
        I=true;
    else
        S.cmd_samples=0;
        S.expires=0;
    end;
else
end;
O(T,x,p,i,M,I);
return p;
end;
end);
o.hooked=G.SampleInput~=b;
A(nil);
h.connect(t.CharacterAdded,function(b)S.clear();
o.release();
A(b);
end);
end;
end;
h.teardown(function()S.clear();
o.hooked=false;
o.release();
A(nil);
end);
return j;
end;
D.X=function()local j,h,b,K,S=D.load("b"),D.load("q"),D.load("f"),D.load("a"),D.load("j");
local o=h.misc;
local h=j.lp;
local t=j.hook;
local G=b.trim;
local b=S.flash_fx;
local i=S.smoke_fx;
local Y=S.tracer_fx;
local O=S.camera;
local T,x=tonumber(S.constants and S.constants.DEFAULT_CAMERA_FOV)or 70,{};
local function p(A)if type(b)~="table"then return;
end;
if A then
    if not(x.flash)then
        x.flash=b.Flash;
        function b.Flash()return false;
    end;
end;
elseif  x.flash then
    b.Flash=x.flash;
    x.flash=nil;
end;
end;
local b;
local A=type(i)=="table"and rawget(i,"Create")or nil;
if type(A)=="function"then b=K.detour(A,j.newc(function(...)if o.smoke then
    return nil;
end;
return b(...);
end));
else
end;
local function M(a)if x.smoke==a then
    return;
elseif  type(i)~="table"then return;
end;
x.smoke=a;
if not(b)then
    if A then
        i.Create=a and function()end
        or A;
    end;
end;
if a then
    if type(i.DestroyAll)=="function"then pcall(i.DestroyAll);
end;
end;
end;
local function b(i)if type(Y)~="function"then return;
elseif  type(t)~="function"then return;
end;
if i then
    if not(x.tracer)then
        x.tracer=t(Y,function()end);
    end;
elseif  x.tracer then
    pcall(t,Y,x.tracer);
    x.tracer=nil;
end;
end;
local function t(i)if type(O)~="table"then return;
elseif  type(O.updateCameraFOV)~="function"then return;
end;
if i then
    if not(x.fov)then
        local i=O.updateCameraFOV;
        x.fov=i;
        function O.updateCameraFOV()return i(T);
    end;
end;
elseif  x.fov then
    O.updateCameraFOV=x.fov;
    x.fov=nil;
end;
end;
local i=j.weak();
local function Y(O)local T,x=i[O];
if T then
    x=T;
else
    x={parts={},guis={},dirty=true};
    i[O]=x;
    local function i()x.dirty=true;
end;
x.added=O.DescendantAdded:Connect(i);
x.gone=O.DescendantRemoving:Connect(i);
end;
if x.dirty then
    x.dirty=false;
    local i,T,A,a,B=x.parts,x.guis,O:GetDescendants(),0,0;
    for O=1,#A,1 do
        local N=A[O];
        if N:IsA("MeshPart")then
            a+=1;
            i[a]=N;
        else
            if N:IsA("SurfaceGui")then
                B+=1;
                T[B]=N;
            else
            end;
        end;
    end;
    G(i,a);
    G(T,B);
end;
return x;
end;
local function i(O)if O then
    if typeof(O)~="Instance"then return;
end;
else
    return;
end;
local T=Y(O);
local Y,O=T.parts,T.guis;
for x=1,#Y,1 do
    T=Y[x];
    if T.Transparency~=1 then
        T.Transparency=1;
    end;
end;
for Y=1,#O,1 do
    T=O[Y];
    if T.Enabled then
        T.Enabled=false;
    end;
end;
end;
local Y;
local O,T,x,A={},{},{},true;
local function a()if Y then
    if Y.Parent then
        local B=Y;
        return B;
    end;
end;
Y=nil;
local B=h:FindFirstChild("PlayerGui");
if not(B)then
    return nil;
end;
local h=B:FindFirstChild("MainGui");
h=h and(h:FindFirstChild("Gameplay"));
h=h and(h:FindFirstChild("Middle"));
return h and(h:FindFirstChild("SniperScope"));
end;
local function h()for B=#O,1,-1 do
    O[B]:Disconnect();
    O[B]=nil;
end;
G(T,0);
G(x,0);
Y,A=nil,true;
end;
local B;
local function N(I)if Y==I then
    return;
end;
h();
Y=I;
if not I then
    return;
end;
O[1]=I.DescendantAdded:Connect(function()A=true;
if o.scope then
    B(I);
end;
end);
O[2]=I.DescendantRemoving:Connect(function()A=true;
end);
if I:IsA("GuiObject")then
    O[3]=I:GetPropertyChangedSignal("Visible"):Connect(function()if o.scope then
        if I.Visible then
            I.Visible=false;
        end;
    end;
end);
elseif  I:IsA("LayerCollector")then
    O[3]=I:GetPropertyChangedSignal("Enabled"):Connect(function()if o.scope then
        if I.Enabled then
            I.Enabled=false;
        end;
    end;
end);
end;
A=true;
end;
local function O(I)I.Visible=false;
end;
local function I(R)R.Enabled=false;
end;
local function R(n)n.ImageTransparency=1;
end;
B=function(n)if not(n)then
    return;
end;
if n:IsA("GuiObject")then
    pcall(O,n);
elseif  n:IsA("LayerCollector")then
    pcall(I,n);
end;
if A then
    A=false;
    local A,E=n:GetDescendants(),0;
    for n=1,#A,1 do
        local d=A[n];
        if d:IsA("UIStroke")then
            E+=1;
            T[E]=d;
            x[E]=1;
        else
            if d:IsA("GuiObject")then
                E+=1;
                T[E]=d;
                x[E]=(d:IsA("ImageLabel")or d:IsA("ImageButton"))and 2 or 0;
            else
            end;
        end;
    end;
    G(T,E);
    G(x,E);
end;
for G=1,#T,1 do
    local A,n=T[G],x[G];
    if n==1 then
        if A.Enabled then
            pcall(I,A);
        end;
    else
        if A.Visible then
            pcall(O,A);
        end;
        if n==2 then
            if A.ImageTransparency~=1 then
                pcall(R,A);
            end;
        end;
    end;
end;
end;
j={removals=function(G)o.scope=G.scope==true;
o.flash=G.flash==true;
o.smoke=G.smoke==true;
o.hands=G.hands==true;
o.bullets=G.bullets==true;
p(o.flash);
M(o.smoke);
b(o.bullets);
t(o.scope);
end,sync=function()if not(o.scope)then
    if Y then
        h();
    end;
    return;
end;
local G=a();
N(G);
B(G);
G=S.inventory;
if not G then
    return;
end;
local S=G.peekCurrentEquippedForMovement();
if S then
    if S.IsDestroyed then
        return;
    end;
else
    return;
end;
G=S.Viewmodel;
S=G and G.Bobble;
if not S then
    return;
end;
i(S.Scope);
i(S.ScopeReticlePart);
end,unload=function()p(false);
M(false);
b(false);
t(false);
o.scope=false;
o.hands=false;
h();
end
};
K.teardown(j.unload);
return j;
end;
D.Y=function()local j=D.load("b");
local h,b=j.module(j.storage,"Components","Common","WeaponTimings"),{};
b.last=j.weak();
b.global_last=0;
b.min_interval=function(j)local K=0.05;
if type(j)~="table"then return K;
end;
if type(h)=="table"then if type(h.MinShotInterval)=="function"then local S,o=pcall(h.MinShotInterval,j);
K=if S then
    if type(o)=="number"then if o>0 then
        if o<math.huge then
            if o>K then
                o
            else
                K
            else
                K
            else
                K
            else
                K
            else
                K;
            else
            end;
        else
        end;
        local h=tonumber(j.FireRate);
        K=if h then
            if h>0 then
                if h>K then
                    h
                else
                    K
                else
                    K
                else
                    K;
                    h=j.FireModes;
                    if type(h)=="table"then j=h.Primary;
                    if type(j)=="table"then local S=tonumber(j.FireRate);
                    K=if S then
                        if S>0 then
                            if S<K then
                                S
                            else
                                K
                            else
                                K
                            else
                                K;
                            else
                            end;
                            local j=h.Secondary;
                            if type(j)=="table"then local h=tonumber(j.FireRate);
                            K=if h then
                                if h>0 then
                                    if h<K then
                                        h
                                    else
                                        K
                                    else
                                        K
                                    else
                                        K;
                                    else
                                    end;
                                else
                                end;
                                return if K<0.05 then
                                    0.05
                                else
                                    K;
                                end;
                                b.wait=function(j,h,K)K=K or os.clock();
                                local S=if h==nil then
                                    if j then
                                        j.Properties
                                    else
                                        h
                                    else
                                        h;
                                        local o,t=b.min_interval(S),b.global_last;
                                        if j then
                                            h=b.last[j];
                                            t=if h then
                                                if h>t then
                                                    h
                                                else
                                                    t
                                                else
                                                    t;
                                                else
                                                end;
                                                j=t+o-K;
                                                if j>0 then
                                                    return j;
                                                end;
                                                return 0;
                                            end;
                                            b.ready=function(j,h,K)return b.wait(j,h,K)<=0;
                                        end;
                                        b.mark=function(j,h)h=h or os.clock();
                                        if j then
                                            b.last[j]=h;
                                        end;
                                        b.global_last=h;
                                    end;
                                    b.clear=function(j)if j then
                                        b.last[j]=nil;
                                    end;
                                end;
                                return b;
                            end;
                            D.Z=function()local j,h,b,K=D.load("b"),D.load("a"),D.load("j"),D.load("V");
                            local S=D.load("Y");
                            local o=j.workspace;
                            local t=j.input;
                            local G=j.plain;
                            local i=math.clamp;
                            local Y=table.pack;
                            local O=table.unpack;
                            local T,x,p=Enum.UserInputType.MouseButton1,false,false;
                            local A=b.platform;
                            if type(A)=="function"then local M,a=pcall(A);
                            j.reclaim();
                            x=M and type(a)=="table"and table.find(a,"Mobile")~=nil and#a<=1;
                        else
                        end;
                        A=b.mobile_shoot;
                        if x then
                            if type(A)=="table"then if type(rawget(A,"SetManualFireHeld"))=="function"then h.field(A,"SetManualFireHeld",function(b)local function A(M,...)p=M==true;
                            return b(M,...);
                        end;
                        return A;
                    end);
                end;
            end;
        end;
        local b,A=x,{alive=true,generation=0};
        A.forcing=j.weak();
        A.intent=j.weak();
        A.manual=j.weak();
        A.last_target=j.weak();
        A.pending=j.weak();
        A.last_shot=0;
        A.last_scan=0;
        A.props=nil;
        A.origin=nil;
        A.target=nil;
        A.held=function()if b then
            local j=p;
            return j;
        end;
        return t:IsMouseButtonPressed(T);
    end;
    A.open_gate=function(j)local b=rawget(j,"ShootDelayThread");
    if b then
        pcall(task.cancel,b);
    end;
    j.ShootDelayThread=nil;
    j.IsShooting=false;
    j.NextShotDue=nil;
end;
A.can_force=function(j,b)if j then
    if j.IsDestroyed then
        return false;
    elseif  not(j.IsEquipped)then
        return false;
    end;
else
    return false;
end;
if j.IsReloading then
    return false;
elseif  j.IsAdjustingSuppressor then
    return false;
end;
if type(j.Rounds)~="number"then return false;
elseif  j.Rounds<=0 then
    return false;
end;
local t=j.Properties;
if t then
    if t.Class~="Weapon"then return false;
end;
else
    return false;
end;
if b=="rapid"then if j.IsChargeFiring then
    return false;
elseif  j.IsBurstShooting then
    return false;
end;
if t.ShootingOptions=="Revolver"then return false;
end;
end;
return true;
end;
A.has_pending=function(j)for b,b in A.pending,nil,nil do
    if b==j then
        return true;
    end;
end;
return false;
end;
A.bind=function(j,b,t)A.props=j;
A.origin=b;
A.target=t;
end;
A.unbind=function()A.props=nil;
A.origin=nil;
A.target=nil;
end;
A.cancel=function()A.generation=A.generation+1;
for j in A.pending,nil,nil do
    pcall(task.cancel,j);
    A.pending[j]=nil;
end;
for j,b in A.manual,nil,nil do
    A.manual[j]=nil;
    if type(b)=="table"then if b.thread then
        pcall(task.cancel,b.thread);
        b.thread=nil;
    end;
end;
end;
for j in A.last_target,nil,nil do
    A.last_target[j]=nil;
end;
for j in A.intent,nil,nil do
    A.intent[j]=nil;
end;
A.unbind();
end;
A.toward=function(j,b,t,...)local T=o.CurrentCamera;
if T then
    if j then
        if typeof(b)~="Vector3"then return false;
    elseif  typeof(t)~="Vector3"then return false;
end;
else
    return false;
end;
else
    return false;
end;
if(t-b).Magnitude<=1.0E-4 then
    return false;
end;
if not(S.ready(j))then
    return false;
end;
local o,x=T.CFrame,CFrame.lookAt(b,t);
t,b=x:ToEulerAnglesYXZ();
K.weapon=j;
K.cframe=x;
K.yaw=b;
K.pitch=i(x.LookVector.Y,-1,1);
K.expires=os.clock()+0.12;
K.cmd_samples=4;
A.last_target[j]=nil;
A.forcing[j]=(A.forcing[j]or 0)+1;
T.CFrame=x;
x=Y(G(j.shoot,j,...));
T.CFrame=o;
A.last_target[j]=nil;
b=(A.forcing[j]or 1)-1;
A.forcing[j]=b>0 and b or nil;
K.weapon=nil;
K.cframe=nil;
if x[1]then
    S.mark(j);
else
    K.expires=0;
    K.cmd_samples=0;
end;
return O(x,1,x.n);
end;
A.force=function(j,b,o)if not(A.can_force(j,o))then
    return false;
end;
if not(S.ready(j))then
    return false;
end;
A.open_gate(j);
A.last_target[j]=nil;
A.forcing[j]=(A.forcing[j]or 0)+1;
local t,i,Y=tonumber(j.ShotSeq),tonumber(j.Rounds),G(j.shoot,j,O(b,1,b.n));
if o=="rapid"then A.open_gate(j);
end;
b=(A.forcing[j]or 1)-1;
A.forcing[j]=b>0 and b or nil;
A.last_target[j]=nil;
o,b=tonumber(j.ShotSeq),tonumber(j.Rounds);
local G=t and o and o>t;
G=G or(if i then
    if b then
        b<i
    else
        G
    else
        G);
        if Y then
            if G then
                S.mark(j);
                return true;
            end;
        end;
        return false;
    end;
    h.teardown(function()A.alive=false;
    A.cancel();
    K.clear();
end);
return A;
end;
D._=function()local j=D.load("b");
local h,b,K,S=D.load("q"),D.load("f"),D.load("a"),D.load("h");
local o,t=D.load("j"),D.load("Z");
local G=D.load("M");
local i=D.load("T");
local Y=h.misc;
local O=j.lp;
local T=j.workspace;
local x=j.collection;
local p=b.trim;
local b=j.getups;
local A=j.setup;
local M=os.clock;
local a=o.inventory;
local B=o.kinematics;
local N=o.remotes;
local I=o.buy_menu;
local R=o.buy_area;
local n=o.ray_ignore;
local E,d=o.defuse_ui,math.clamp;
local w=math.floor;
local P=math.deg;
local r=math.acos;
local L,L=math.abs,math.max;
local Z=RaycastParams.new();
Z.FilterType=Enum.RaycastFilterType.Exclude;
Z.IgnoreWater=true;
local X=RaycastParams.new();
X.FilterType=Enum.RaycastFilterType.Exclude;
X.IgnoreWater=true;
local q=RaycastParams.new();
q.FilterType=Enum.RaycastFilterType.Exclude;
q.IgnoreWater=true;
q.CollisionGroup="Bullet";
local U={};
local z,J,y,f,k=Vector3.new(0,-5,0),0,1,2,3;
local g={phase=J,session=0,since=0,sent=0,sent_at=0,acked=0,final=0,total=10,bomb=nil,retry=0,fails=0,spot=nil,out=false,orphan=0};
local Q,c=type(E)=="table"and rawget(E,"StartDefuse")or nil;
if type(Q)=="function"and type(b)=="function"then h,E=pcall(b,Q);
if h and type(E)=="table"then o=0;
for h,H in E,nil,nil do
    if type(H)=="number"then o+=1;
    c=h;
else
end;
end;
if o~=1 then
    c=nil;
else
end;
else
end;
else
end;
local h,o={pending={},tried={},last=0,wait_until=0,was_open=false,was_inside=false,team="",generation=-1,game_state=""},0;
if O:GetAttribute("IsLocallyDefusingBomb")==true then
    if O:GetAttribute("IsDefusingBomb")~=true then
        O:SetAttribute("IsLocallyDefusingBomb",nil);
    end;
end;
local function E()if a then
    if type(a.peekCurrentEquippedForMovement)~="function"then return nil;
end;
else
    return nil;
end;
local H,_=pcall(a.peekCurrentEquippedForMovement);
if H then
    if _ then
        if _.IsDestroyed then
            return nil;
        end;
    else
        return nil;
    end;
else
    return nil;
end;
return _;
end;
local function H()local _=O.Character;
if _ then
    if not(_:IsDescendantOf(T))then
        return nil;
    end;
else
    return nil;
end;
if _:GetAttribute("Dead")~=false then
    return nil;
end;
local s=_:GetAttribute("Health");
if typeof(s)~="number"then return nil;
elseif  s<=0 then
    return nil;
end;
return _;
end;
local function _(s)local F=s.Character;
if F then
    if not(F:IsDescendantOf(T))then
        return nil;
    end;
else
    return nil;
end;
if F:GetAttribute("Dead")~=false then
    return nil;
end;
s=F:GetAttribute("Health");
if typeof(s)~="number"then return nil;
elseif  s<=0 then
    return nil;
end;
return F;
end;
local function s(F)if F==O then
    return false;
end;
if T:GetAttribute("Gamemode")=="Deathmatch"then return true;
end;
local v,u=O:GetAttribute("Team"),F:GetAttribute("Team");
if v then
    if not(u)then
        return false;
    end;
else
    return false;
end;
if v~="Counter-Terrorists"then if v~="Terrorists"then return false;
end;
end;
if u~="Counter-Terrorists"then if u~="Terrorists"then return false;
end;
end;
return v~=u;
end;
local function F(v,u,V)local e=0;
if v then
    e=1;
    U[e]=v;
else
end;
if u then
    e+=1;
    U[e]=u;
else
end;
v=T:FindFirstChild("Debris");
if v then
    e+=1;
    U[e]=v;
else
end;
v,u=S.all();
for l=1,u,1 do
    local u=v[l].Character;
    if u then
        if u~=V then
            l=e+1;
            U[l]=u;
            e=l;
        else
        end;
    else
    end;
end;
return p(U,e);
end;
local v={plant=function()local u=E();
local V=u and u.Properties;
if V then
    if V.Class~="C4"then return;
elseif  type(u.shoot)~="function"then return;
end;
else
    return;
end;
V=H();
if V then
    if u.IsPlanting then
        return;
    end;
else
    return;
end;
if tick()-(u.PlantStartedTick or 0)<0.55 then
    return;
end;
local e=V.PrimaryPart;
if not(e)then
    return;
end;
if B then
    if type(B.isOnGround)=="function"then if not(B.isOnGround(V))then
        return;
    end;
end;
end;
Z.FilterDescendantsInstances=F(V,T.CurrentCamera);
V=T:Raycast(e.Position,z,Z);
if V then
    if not(V.Instance)then
        return;
    end;
else
    return;
end;
if V.Instance:HasTag("PlantArea")then
    if V.Instance:GetAttribute("Site")==nil then
        return;
    end;
else
    return;
end;
j.plain(u.shoot,u);
end
};
local function B()local Z=x:GetTagged("Bomb");
for x=1,#Z,1 do
    local z=Z[x];
    if z:IsDescendantOf(T)then
        if z:GetAttribute("Defused")~=true then
            if z:GetAttribute("Exploded")~=true then
                if z:GetAttribute("Exploding")~=true then
                    if z:GetAttribute("BombPlanted")~=nil then
                        return z;
                    end;
                end;
            end;
        end;
    end;
end;
return nil;
end;
local function x()local Z,z=S.all();
for u=1,z,1 do
    local z=Z[u];
    if z~=O then
        if z:GetAttribute("IsDefusingBomb")==true then
            return z;
        end;
    end;
end;
return nil;
end;
local function Z()local z=g.session;
if c then
    local u,V=pcall(b,Q);
    local b=u and type(V)=="table"and V[c]or nil;
    z=if type(b)=="number"then if b>z then
        b
    else
        z
    else
        z;
    else
    end;
    return w(z);
end;
local function b()local w=Z()%4294967295+1;
g.session=w;
if c then
    if type(A)=="function"then pcall(A,Q,c,w);
end;
end;
return w;
end;
local function A()local w=tonumber(O:GetAttribute("Ping"));
if not(w)then
    return 0.15;
end;
return d(w/1000,0,1);
end;
v.stop_defuse=function(w)local z=g.phase;
if z==J then
    if not(i.on)then
        return;
    end;
end;
g.phase=J;
g.bomb=nil;
g.final=0;
i.release();
if z~=f then
    if z~=k then
        return;
    end;
end;
if O:GetAttribute("IsLocallyDefusingBomb")~=nil then
    O:SetAttribute("IsLocallyDefusingBomb",nil);
end;
z=w and N and N.C4 and N.C4.CancelDefuse;
if z then
    pcall(z.Send,{SessionId=g.session});
end;
end;
local function w(z,Q)g.fails=g.fails+1;
g.spot=Q;
g.retry=z+(g.fails>=2 and 1.5 or 0.6);
end;
local function z(Q)local c=b();
g.phase=f;
g.sent=Q;
g.sent_at=T:GetServerTimeNow();
g.acked=0;
g.final=0;
g.total=O:GetAttribute("HasDefuseKit")==true and 5 or 10;
O:SetAttribute("IsLocallyDefusingBomb",true);
if not(pcall(N.C4.StartDefuse.Send,{SessionId=c}))then
    v.stop_defuse(false);
    g.retry=Q+0.5;
end;
end;
local function b(Q,c)g.session=Z();
g.phase=k;
g.bomb=c;
g.since=Q;
g.sent=Q;
g.sent_at=T:GetServerTimeNow()-12;
g.acked=Q;
g.final=0;
g.orphan=0;
g.total=O:GetAttribute("HasDefuseKit")==true and 5 or 10;
O:SetAttribute("IsLocallyDefusingBomb",true);
end;
v.defuse=function()local Z,Q,c=M(),N and N.C4,H();
local M,N=c and c.PrimaryPart,B();
c=N and N.PrimaryPart;
if(if Q then
    not M
else
    not Q)or not c or O:GetAttribute("Team")~="Counter-Terrorists"then v.stop_defuse(c~=nil);
    g.out=false;
    g.fails=0;
    g.spot=nil;
    return;
end;
local B=M.Position;
local u,V=(B-c.Position).Magnitude,O:GetAttribute("IsDefusingBomb")==true;
if i.broke then
    v.stop_defuse(true);
    g.out=true;
    return;
end;
if g.phase~=J then
    if g.bomb~=N then
        v.stop_defuse(true);
        return;
    end;
end;
if g.spot then
    if(B-g.spot).Magnitude>0.75 then
        g.fails=0;
        g.spot=nil;
    end;
end;
local e,l=x(),O:GetAttribute("IsLocallyDefusingBomb")==true;
if g.phase<=y then
    if V then
        if l then
            g.orphan=0;
        elseif  e then
            g.orphan=0;
        elseif  g.out then
            g.orphan=0;
        elseif  u<=10 then
            if g.orphan==0 then
                g.orphan=Z;
            elseif  Z-g.orphan>1 then
                i.release();
                b(Z,N);
            end;
        else
            g.orphan=0;
        end;
    else
        g.orphan=0;
    end;
else
    g.orphan=0;
end;
if g.phase<=y then
    if V or e or l or N:GetAttribute("IsGettingDefused")==true then
        v.stop_defuse(false);
        g.retry=L(g.retry,Z+0.5);
        return;
    end;
elseif  e then
    if not(V)then
        v.stop_defuse(true);
        g.retry=Z+0.5;
        return;
    end;
end;
if g.out then
    if u<=5.5 then
        if Z-i.input_at<0.5 then
            return;
        end;
    end;
    g.out=false;
end;
if g.phase==J then
    if u>5 then
        return;
    elseif  Z<g.retry then
        return;
    elseif  g.fails>=3 then
        return;
    end;
    g.phase=y;
    g.since=Z;
    g.bomb=N;
    i.engage(c.Position);
    if not(i.hooked)then
        z(Z);
    end;
    return;
end;
i.engage(c.Position);
if g.phase==y then
    c=i.still>=6 or i.ground and Z-g.since>0.75;
    if u>5.25 or c and u>5 then
        v.stop_defuse(false);
        return;
    end;
    if Z-g.since>2 then
        v.stop_defuse(false);
        w(Z,B);
        return;
    end;
    if c then
        if i.samples>=10 then
            z(Z);
        end;
    end;
    return;
end;
if g.phase==f then
    if not(V)then
        if Z-g.sent>1+A()*2 then
            v.stop_defuse(true);
            w(Z,B);
        end;
        return;
    end;
    g.phase=k;
    g.acked=Z;
    g.final=0;
end;
if not(V)then
    v.stop_defuse(false);
    w(Z,B);
    return;
end;
B,e,M=Z-g.acked,O:GetAttribute("DefuseStartTime"),T:GetServerTimeNow();
if(if typeof(e)=="number"then if e>=g.sent_at-1 then
    if e<=M then
        M-e
    else
        B
    else
        B
    else
        B)>=g.total+0.05 and(g.final==0 or Z-g.final>=0.5)then
            g.final=Z;
            pcall(Q.Defused.Send);
        end;
    end;
    local function b(i,x)if i then
        if not(x)then
            return false;
        end;
    else
        return false;
    end;
    local A,M=i.PrimaryPart or i:FindFirstChild("HumanoidRootPart"),x.PrimaryPart or x:FindFirstChild("HumanoidRootPart");
    if A then
        if not(M)then
            return false;
        end;
    else
        return false;
    end;
    return P(r(d(M.CFrame.LookVector:Dot((A.Position-M.Position).Unit),-1,1)))>100;
end;
local function i(x,A,M,B)local N;
if type(n)=="function"then local w,P=pcall(n);
N=if w then
    if type(P)=="table"then P
else
    N
else
    N;
else
end;
X.FilterDescendantsInstances=N or F(x,T.CurrentCamera);
local N,n=S.all();
local w,P,r;
for L=1,n,1 do
    x=N[L];
    if s(x)then
        L=_(x);
        if L then
            local x=L:FindFirstChild("Head")or L:FindFirstChild("UpperTorso")or L.PrimaryPart;
            if x then
                local N=x.Position-A;
                local n=N.Magnitude;
                if n>0.05 and n<=B and(if w then
                    n<w
                else
                    not w)then
                        local B=N.Unit*M;
                        local M=T:Raycast(A,B,X)or(T:Spherecast(A,1.5,B,X));
                        if M then
                            if M.Instance then
                                if M.Instance:IsDescendantOf(L)then
                                    w,P,r=n,L,x;
                                else
                                end;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                else
                end;
            else
            end;
        else
        end;
    end;
    return P,r;
end;
v.knife=function()local x=E();
local A=x and x.Properties;
if A then
    if A.Class~="Melee"then return;
elseif  type(x.shoot)~="function"then return;
end;
else
    return;
end;
if x.IsShooting then
    return;
end;
if x.WeaponEquippedTick then
    if tick()-x.WeaponEquippedTick<=1 then
        return;
    end;
end;
local M=H();
if M then
    if not(M.PrimaryPart)then
        return;
    end;
else
    return;
end;
local B=M:FindFirstChild("Head")or M.PrimaryPart;
if not(B)then
    return;
end;
local N,n=tonumber(A.Range)or 3,d(tonumber(Y.knife_range)or 3.5,2,5);
local A,w=i(M,B.Position,N,n);
if A then
    if not(w)then
        return;
    end;
else
    return;
end;
t.toward(x,B.Position,w.Position,Y.knife_heavy and b(M,A));
end;
v.zeus=function()local b=E();
if b then
    if b.Properties then
        if b.Name~="Zeus x27"then return;
    end;
else
    return;
end;
else
    return;
end;
if b.IsShooting then
    return;
elseif  b.IsReloading then
    return;
end;
if typeof(b.Rounds)=="number"then if b.Rounds<=0 then
    return;
end;
end;
local i=H();
if i then
    if not(i.PrimaryPart)then
        return;
    end;
else
    return;
end;
local x=T.CurrentCamera;
if not(x)then
    return;
end;
local A,M,B,N=d(Y.zeus_range,5,13.5),G.origin(x),S.all();
local S,G;
for n=1,N,1 do
    local d=B[n];
    if s(d)then
        n=_(d);
        if n then
            local d=n:FindFirstChild("HumanoidRootPart");
            if d then
                local w=(d.Position-M).Magnitude;
                if w<=A then
                    if S then
                        if w<S then
                            S,G=w,n;
                        else
                        end;
                    else
                        S,G=w,n;
                    end;
                else
                end;
            else
            end;
        else
        end;
    else
    end;
end;
if not(G)then
    return;
end;
B=G:FindFirstChild("Head")or G:FindFirstChild("UpperTorso")or G.PrimaryPart;
if not B then
    return;
end;
N=B.Position-M;
local S=N.Magnitude;
if S<0.5 then
    return;
elseif  S>A then
    return;
end;
q.FilterDescendantsInstances=F(i,x,G);
i=T:Raycast(M,N,q);
if i then
    if i.Instance then
        if not(i.Instance:IsDescendantOf(G))then
            return;
        end;
    end;
end;
t.toward(b,M,B.Position);
end;
v.reload=function()local b=E();
local S=b and b.Properties;
if S then
    if S.Class~="Weapon"then return;
end;
else
    return;
end;
if b.IsReloading then
    return;
elseif  b.IsShooting then
    return;
elseif  b.IsAdjustingSuppressor then
    return;
end;
if t.forcing[b]then
    return;
elseif  t.manual[b]then
    return;
elseif  t.has_pending(b)then
    return;
end;
local G,i=tonumber(b.Rounds),tonumber(S.Rounds)or 30;
if G then
    if G>=i then
        return;
    elseif  G>=Y.auto_reload_min then
        return;
    end;
else
    return;
end;
i=tick();
if i-o<0.8 then
    return;
end;
if t.held()then
    return;
end;
o=i;
j.plain(b.reload,b);
end;
local j,b={"Pistols","Mid Tier","Rifles","Grenades"},{{"AK-47","M4A1-S","M4A4"},{"Galil AR","FAMAS"},{"SG 553","AUG"},{"MAC-10","MP9"},{"Sawed-Off","MAG-7"},{"Glock-18","USP-S","P2000"},{"Tec-9","Five-SeveN"},{"Molotov","Incendiary Grenade"}};
local function S()local o={};
if a then
    if type(a.GetEquippedInventoryItem)~="function"then return o;
end;
else
    return o;
end;
for t=1,#j,1 do
    local G=j[t];
    for j=1,8,1 do
        t=("Loadout.%s.Options.%d"):format(G,j);
        local j,G=pcall(a.GetEquippedInventoryItem,O,t);
        if j then
            if G then
                if type(G.Name)=="string"then o[G.Name]=t;
            end;
        end;
    end;
end;
end;
local j,t=pcall(a.GetEquippedInventoryItem,O,"Equipped.Equipped Zeus x27");
if j then
    if t then
        if t.Name=="Zeus x27"then o[t.Name]="Equipped.Equipped Zeus x27";
    end;
end;
end;
return o;
end;
local function j(o,t)if t[o]then
    return o,t[o];
end;
for G=1,#b,1 do
    local i=b[G];
    if table.find(i,o)then
        for o=1,#i,1 do
            G=i[o];
            if t[G]then
                return G,t[G];
            end;
        end;
        break;
    end;
end;
return nil,nil;
end;
local function o(t,G)if G[t]then
    return true;
end;
for i=1,#b,1 do
    local x=b[i];
    if table.find(x,t)then
        for b=1,#x,1 do
            if G[x[b]]then
                return true;
            end;
        end;
        break;
    end;
end;
return false;
end;
local function b()local t,G,i,x,A={},false,false,false,false;
if a then
    if type(a.getCurrentInventory)=="function"then local M,B=pcall(a.getCurrentInventory);
    if M then
        if type(B)=="table"then local M,a,N,n=true,G,x,i;
        for d,w in B,nil,nil do
            d=type(w)=="table"and w._items or nil;
            if type(d)=="table"then local B=w._settings;
            local w=type(B)=="table"and B._strict_type=="Melee";
            a=if w then
                true
            else
                a;
                for B,P in d,nil,nil do
                    if type(P)=="table"then if P.IsDestroyed~=true then
                        if type(P.Name)=="string"then t[P.Name]=(t[P.Name]or 0)+1;
                        B=true;
                        N,n=B,if w then
                            true
                        else
                            n;
                        else
                        end;
                    else
                    end;
                else
                end;
            end;
        else
        end;
    end;
    G,i,x,A=a,n,N,M;
else
end;
else
end;
else
    local M,a=true,true;
    x,A=a,M;
end;
else
    local M,a=true,true;
    x,A=a,M;
end;
local M=E();
if M then
    if type(M.Name)=="string"then if not(t[M.Name])then
        t[M.Name]=1;
    end;
end;
end;
return t,A and(G and i or(if G then
    not G
else
    x));
end;
local function t(G)table.clear(h.pending);
local i=O:GetAttribute("Team");
if i~="Terrorists"then if i~="Counter-Terrorists"then return;
end;
end;
local x,A,M=S(),{},0;
local function S(a)if a then
    if a==""then return;
elseif  a=="none"then return;
end;
else
    return;
end;
local B,N=j(a,x);
if B then
    if not(N)then
        return;
    end;
else
    return;
end;
if o(B,G)then
    return;
elseif  o(B,h.tried)then
    return;
elseif  A[B]then
    return;
end;
A[B]=true;
M+=1;
h.pending[M]={name=B,path=N,fails=0};
end;
S(Y.buy_primary);
S(Y.buy_secondary);
if Y.buy_zeus then
    S("Zeus x27");
end;
i=Y.buy_nades;
if type(i)=="table"then for j=1,#i,1 do
    S(i[j]);
end;
end;
end;
v.autobuy=function()if I then
    if type(I.purchase)~="function"then return;
elseif  not(R)then
    return;
end;
else
    return;
end;
if not(H())then
    return;
end;
local j=T:GetAttribute("Gamemode");
if j~="Bomb Defusal"then if j~="Hostage Rescue"then return;
end;
end;
j=O:GetAttribute("Team")or"";
if j~="Terrorists"then if j~="Counter-Terrorists"then return;
end;
end;
local S=T:GetAttribute("GameState")or"";
local G,i,T=O:GetAttribute("BuyMenu")==true or S=="Buy Period",pcall(R,O);
local x,A,M=if i then
    T==true
else
    false,tonumber(O:GetAttribute("CharacterGeneration"))or-1,tick();
    if S~=h.game_state then
        if S=="Buy Period"then table.clear(h.tried);
        Y.buy_dirty=true;
        h.wait_until=0;
    end;
    h.game_state=S;
end;
if G then
    if not(h.was_open)then
        Y.buy_dirty=true;
    end;
end;
if x then
    if not(h.was_inside)then
        Y.buy_dirty=true;
    end;
end;
if j~=h.team or A~=h.generation then
    table.clear(h.tried);
    Y.buy_dirty=true;
    h.wait_until=0;
end;
h.was_open=G;
h.was_inside=x;
h.team=j;
h.generation=A;
if G then
    if not(x)then
        return;
    end;
else
    return;
end;
T,j=b();
if j then
    if h.wait_until>0 then
        h.wait_until=0;
        Y.buy_dirty=true;
    end;
else
    if h.wait_until<=0 then
        h.wait_until=M+2;
    end;
    if M<h.wait_until then
        Y.buy_dirty=true;
        return;
    end;
end;
if Y.buy_dirty then
    Y.buy_dirty=false;
    t(T);
end;
j=h.pending[1];
while j and(o(j.name,T)or o(j.name,h.tried))do
    table.remove(h.pending,1);
    j=h.pending[1];
end;
if j then
    if M-h.last<0.38 then
        return;
    end;
else
    return;
end;
h.last=M;
if pcall(I.purchase,j.name,j.path,false)then
    h.tried[j.name]=true;
    table.remove(h.pending,1);
else
    j.fails=j.fails+1;
    if j.fails>=3 then
        table.remove(h.pending,1);
    end;
end;
end;
v.step=function()if Y.auto_plant then
    pcall(v.plant);
end;
if Y.auto_defuse then
    pcall(v.defuse);
else
    v.stop_defuse(true);
end;
if Y.knife then
    pcall(v.knife);
end;
if Y.zeus then
    pcall(v.zeus);
end;
if Y.auto_reload then
    pcall(v.reload);
end;
if Y.auto_buy then
    pcall(v.autobuy);
end;
end;
K.connect(O.CharacterAdded,function()v.stop_defuse(true);
g.retry=0;
g.fails=0;
g.spot=nil;
g.out=false;
end);
K.teardown(function()v.stop_defuse(true);
table.clear(h.pending);
table.clear(h.tried);
p(U,0);
end);
return v;
end;
D.aa=function()local j=D.load("b");
local h,b=D.load("q"),D.load("f");
local K=D.load("a");
local S=h.notify;
local o=h.world;
local t=j.workspace;
local G=j.guiservice;
local i=math.clamp;
local Y=math.max;
local O,O=math.floor,{};
m:rH(O,0,Vector2.new(0.70710678,-0.70710678),Vector2.new(-0.70710678,-0.70710678),Vector2.new(-0.70710678,0.70710678),Vector2.new(0.70710678,0.70710678));
local m,T={-45,45,-45,45};
local function x()if T then
    if T.Parent then
        local p=T;
        return p;
    end;
end;
T=j.screen(1000);
if T then
    K.own(T);
end;
local p=T;
return p;
end;
local function p(A)local M=Instance.new("Frame");
M.AnchorPoint=Vector2.new(0.5,0.5);
M.BackgroundColor3=Color3.new(1,1,1);
M.BackgroundTransparency=0;
M.BorderSizePixel=0;
M.Visible=false;
M.ZIndex=10;
local a=Instance.new("UICorner");
a.CornerRadius=UDim.new(1,0);
a.Parent=M;
a=Instance.new("UIStroke");
a.Thickness=1.25;
a.Color=Color3.new();
a.Transparency=0;
a.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;
a.LineJoinMode=Enum.LineJoinMode.Round;
a.Parent=M;
M.Parent=A;
return{frame=M,stroke=a};
end;
local function A()local M=x();
if not(M)then
    return nil;
end;
local a={};
for B=1,4,1 do
    a[B]=p(M);
end;
return a;
end;
local function p(M)if not(M)then
    return;
end;
for a=1,4,1 do
    M[a].frame.Visible=false;
end;
end;
local M,a={},{};
local function B()local N=table.remove(M);
if N then
    local I=x();
    if I then
        for R=1,4,1 do
            if N[R].frame.Parent~=I then
                N[R].frame.Parent=I;
            end;
        end;
    end;
    return N;
end;
return A();
end;
local function A(N)if not(N.arms)then
    return;
end;
p(N.arms);
M[#M+1]=N.arms;
N.arms=nil;
end;
local N={Camera=nil};
N.CFrame=CFrame.new();
N.ViewportSize=Vector2.zero;
N.FieldOfView=70;
N.Override=false;
local function I()local R=o.view;
if type(R)=="table"then if type(R.Resolve)=="function"then local n,E=pcall(R.Resolve);
if n then
    if type(E)=="table"then if typeof(E.CFrame)=="CFrame"then if typeof(E.ViewportSize)=="Vector2"then return E;
end;
end;
end;
end;
end;
end;
R=t.CurrentCamera;
if not R then
    return nil;
end;
N.Camera=R;
N.CFrame=R.CFrame;
N.ViewportSize=R.ViewportSize;
N.FieldOfView=R.FieldOfView;
return N;
end;
local function t(N,R)local n=o.view;
if type(n)=="table"then if type(n.Project)=="function"then local o,E,d,w=pcall(n.Project,R,N);
if o then
    return E,d,w;
end;
end;
end;
n=N and N.Camera;
if not n then
    return nil,false,-math.huge;
end;
local o,N=n:WorldToViewportPoint(R);
return Vector2.new(o.X,o.Y),N,o.Z;
end;
local function o(N,R,n)if not(n)then
    return false;
end;
for E=1,#n,1 do
    local d=n[E];
    if typeof(d)=="Instance"then if d.Parent then
        if d.Visible then
            local n,E=d.AbsolutePosition+R,d.AbsoluteSize;
            if N.X>=n.X then
                if N.X<=n.X+E.X then
                    if N.Y>=n.Y then
                        if N.Y<=n.Y+E.Y then
                            return true;
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
end;
return false;
end;
local function N(R,n,E,d,w,P,r)local L=R.frame;
L.Position=UDim2.fromOffset(n.X,n.Y);
L.Size=UDim2.fromOffset(d,w);
L.Rotation=E;
L.BackgroundColor3=P;
L.BackgroundTransparency=1-r;
L.Visible=r>0.001;
R.stroke.Thickness=Y(1,w*0.22);
R.stroke.Transparency=1-r;
end;
local function R(n,E,d)local w=x();
if not(w)then
    return;
end;
local x=i(tonumber(n.size)or 14,4,24);
local P,r,L,Z=x*0.95,Y(2,x*0.32),Y(2,x*0.22),n.arms;
for Y=1,4,1 do
    x=Z[Y];
    if x.frame.Parent~=w then
        x.frame.Parent=w;
    end;
    N(x,E+O[Y]*(L+P*0.5),m[Y],P,r,n.col,d);
end;
end;
h={emit=function(m,Y)local O=S.marks[m];
if O then
    if S.master[m]then
        if not(O.on)then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
Y=if typeof(Y)=="CFrame"then Y.Position
else
    Y;
    if typeof(Y)~="Vector3"then return;
end;
local S=os.clock();
if m=="kill"then for x=#a,1,-1 do
    local N=a[x];
    if N.channel=="hit"then if S-N.born<=2.5 then
        if(N.position-Y).Magnitude<=0.25 then
            A(N);
            b.drop(a,x);
        end;
    end;
end;
end;
end;
local x=B();
if not(x)then
    return;
end;
if#a>=200 then
    local B=table.remove(a,1);
    if B then
        A(B);
    end;
end;
a[#a+1]={arms=x,channel=m,position=Y,col=typeof(O.col)=="Color3"and O.col or Color3.new(1,1,1),size=i(tonumber(O.size)or 14,4,24),duration=i(tonumber(O.fade)or 1,0.1,5),born=S};
end,step=function()local m=#a;
if m==0 then
    return;
end;
local S=I();
if not(S)then
    for Y=m,1,-1 do
        p(a[Y].arms);
    end;
    return;
end;
local Y=j.drawmask();
local j,O=Y and G:GetGuiInset()or Vector2.zero,os.clock();
for G=m,1,-1 do
    local m=a[G];
    local x=(O-m.born)/m.duration;
    if x>=1 then
        A(m);
        b.drop(a,G);
    else
        local G,O,A=t(S,m.position);
        if typeof(G)=="Vector2"then if O then
            if type(A)=="number"then if A>0.05 then
                if o(G,j,Y)then
                    p(m.arms);
                else
                    local j=i(x,0,1);
                    R(m,G,1-j*j*(3-2*j));
                end;
            else
                p(m.arms);
            end;
        else
            p(m.arms);
        end;
    else
        p(m.arms);
    end;
else
    p(m.arms);
end;
end;
end;
end,unload=function()for m=#a,1,-1 do
    p(a[m].arms);
    a[m]=nil;
end;
b.trim(M,0);
if T then
    pcall(T.Destroy,T);
    T=nil;
end;
end
};
K.teardown(h.unload);
return h;
end;
D.ab=function()local m,j,h=D.load("b"),D.load("q"),D.load("a");
local b=j.notify;
local K=m.workspace;
local S=Color3.fromRGB(133,220,255);
local function o(t)local G=Instance.new("ParticleEmitter");
G.Acceleration=Vector3.new(0,-50,0);
G.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,0.999969,0.999985)),ColorSequenceKeypoint.new(0.25,Color3.new(0.333333,1,0)),ColorSequenceKeypoint.new(1,Color3.new(0.333333,1,0.498039))});
G.Lifetime=NumberRange.new(0.5,1);
G.LightEmission=1;
G.Enabled=false;
G.Orientation=Enum.ParticleOrientation.VelocityParallel;
G.Rate=0;
G.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.6,0),NumberSequenceKeypoint.new(0.5,0.6,0),NumberSequenceKeypoint.new(1,0,0)});
G.Speed=NumberRange.new(15,15);
G.SpreadAngle=Vector2.new(50,-50);
G.Texture="http://www.roblox.com/asset/?id=18540695516";
G.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0,0),NumberSequenceKeypoint.new(0.5,0,0),NumberSequenceKeypoint.new(1,1,0)});
G.Parent=t;
return G;
end;
local function t()local G=Instance.new("Part");
G.Anchored=true;
G.CanCollide=false;
G.CanQuery=false;
G.CanTouch=false;
G.Massless=true;
G.CastShadow=false;
G.Transparency=1;
G.Size=Vector3.new(0.01,0.01,0.01);
G.CFrame=CFrame.new(0,-10000,0);
local i={part=G,emitter=o(G),col=nil,count=30};
G.Parent=K;
h.own(G);
return i;
end;
local o={};
j,m=pcall(t);
if j then
    o.hit=m;
end;
m,j=pcall(t);
if m then
    o.kill=j;
end;
t={emit=function(m,j)local G,i=b.fx[m],o[m];
if G then
    if b.master[m]then
        if G.on then
            if not(i)then
                return;
            end;
        else
            return;
        end;
    else
        return;
    end;
else
    return;
end;
m=nil;
if typeof(j)=="CFrame"then m=j;
else
    if typeof(j)=="Vector3"then m=CFrame.new(j);
else
    return;
end;
end;
if not(i.part.Parent)then
    i.part.Parent=K;
end;
i.part.CFrame=m;
m=typeof(G.col)=="Color3"and G.col or S;
if i.col~=m then
    i.col=m;
    i.emitter.Color=ColorSequence.new(m);
end;
i.emitter:Emit(i.count);
end,unload=function()for m,j in o,nil,nil do
    o[m]=nil;
    if j.part then
        pcall(j.part.Destroy,j.part);
    end;
end;
end
};
h.teardown(t.unload);
return t;
end;
D.ac=function()local m=D.load("b");
local j,h=D.load("q"),D.load("a");
local b,K=D.load("O"),j.notify;
local S=os.clock;
local o=math.min;
local t=math.max;
local G=math.abs;
local i=math.sqrt;
local Y=math.exp;
local O=math.clamp;
local T=Rect.new(64,64,66,66);
local x=Y(-4);
local function p(A,M)local a,B=t(A*130*0.5-1,0),t(G(M*2-1)*130*0.5-1,0);
return(Y(-4*(1-O((i(a*a+B*B)-24)/40,0,1))^2)-x)/(1-x);
end;
local G;
local i,Y,O=h.shared,m.custom_asset,false;
if type(isfile)=="function"then local x,A=pcall(isfile,"bs_health_shot.png");
O=x and A==true;
else
end;
local x;
if type(i.edge_uri)=="string"and O then
    G=i.edge_uri;
    x=G;
else
    if type(writefile)=="function"then if type(Y)=="function"then if buffer then
        j=b.mask(130,130,p);
        if j then
            if pcall(writefile,"bs_health_shot.png",j)then
                local j,b=pcall(Y,"bs_health_shot.png");
                if j then
                    if type(b)=="string"then if#b>0 then
                        i.edge_uri=b;
                        G=b;
                    else
                    end;
                else
                end;
            else
            end;
        else
        end;
    else
    end;
else
end;
else
end;
else
end;
x=G;
end;
if x then
    h.spawn(function()local j=Instance.new("ImageLabel");
    j.Image=x;
    pcall(m.content.PreloadAsync,m.content,{j});
    j:Destroy();
end);
end;
local j,b;
local G,i,O=false,0;
local p=1;
local A,M,a=-1,0,0;
local function B()if j then
    if j.Parent then
        return true;
    end;
end;
if not(x)then
    return false;
end;
j=m.screen(1000);
if not(j)then
    return false;
end;
h.own(j);
b=Instance.new("ImageLabel");
b.BackgroundTransparency=1;
local m=b;
m.Size=UDim2.fromScale(1,1);
b.Image=x;
m=b;
m.ImageColor3=O or K.fx.hit.col;
b.ImageTransparency=1;
m=b;
m.ScaleType=Enum.ScaleType.Slice;
b.SliceCenter=T;
b.Parent=j;
A=1;
return true;
end;
local function m(T)if A~=T then
    if b then
        A=T;
        b.ImageTransparency=T;
    end;
end;
end;
local function T(x)return x*x*(3-2*x);
end;
local function x(N)if N<0.18 then
    local I,R=M,(1-M)*T(N/0.18);
    return I+R;
end;
return 1-T((N-0.18)/0.95);
end;
Y={emit=function(T)local N=K.screen[T];
if N then
    if K.master[T]then
        if not(N.on)then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
if not(B())then
    return;
end;
local T,B=j.AbsoluteSize,b;
B.SliceScale=t(o(T.X,T.Y),180)/180;
B=typeof(N.col)=="Color3"and N.col or K.fx.hit.col;
if O~=B then
    O=B;
    b.ImageColor3=B;
end;
B=G and a or 0;
p=t((tonumber(N.power)or 100)/100,B);
M=p>0 and o(B/p,1)or 0;
i,G=S(),true;
end,step=function()if not(G)then
    return;
end;
local K=S()-i;
if K>=1.13 then
    G,a=false,0;
    m(1);
    return;
end;
a=x(K)*p;
m(1-o(a,3.3333333333333335)*0.3);
end,unload=function()G,a,b,O,A=false,0,nil,nil,-1;
if j then
    pcall(j.Destroy,j);
    j=nil;
end;
end
};
h.teardown(Y.unload);
return Y;
end;
D.ad=function()local m=bit32.bxor;
local j=bit32.lrotate;
local h=bit32.lshift;
local b=bit32.rshift;
local K=bit32.band;
local S=string.byte;
local o=string.char;
local t=string.sub;
local G=table.concat;
local i=table.create;
local Y,O,T,x=math.floor,{91,39,228,145,12,189,122,54,241,72,146,174,99,213,31,140,42,116,176,89,238,19,199,109,159,53,136,76,161,112,219,38},{{2654435769,2246822507},{608135816,3266489909},{3084996962,668265263},{2246822507,374761393}};
local function p(A)if not(x)then
    x={};
    for M=1,64,1 do
        local a=x;
        a[S("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",M)]=M-1;
    end;
end;
local M,a,B,N,I={},#A,0,0,0;
for R=1,a,1 do
    local a=S(A,R);
    R=x[a];
    if R then
        B=B*64+R;
        N+=6;
        if N>=8 then
            N-=8;
            local x=2^N;
            local A=Y(B/x);
            B-=A*x;
            I+=1;
            M[I]=o(A%256);
        else
        end;
    else
        if a~=61 then
            if a~=10 then
                if a~=13 then
                    if a~=32 then
                        if a~=9 then
                            return nil;
                        end;
                    end;
                end;
            end;
        end;
    end;
end;
return G(M);
end;
local function Y(x,A,M)local a=A;
for A=1,#x,1 do
    a=(m(j(m(a,x[A]),7),M));
end;
return a;
end;
local function x(A)local M=#O;
local a=i(M+#A);
for i=1,M,1 do
    a[i]=O[i];
end;
for i=1,#A,1 do
    a[M+i]=S(A,i);
end;
local i=Y(a,T[1][1],T[1][2]);
local O=Y(a,T[2][1],T[2][2]);
local A=Y(a,T[3][1],T[3][2]);
local M=Y(a,T[4][1],T[4][2]);
local Y,T,a,B;
if i==0 and O==0 and A==0 and M==0 then
    i,O,A,M=2654435769,608135816,3084996962,2246822507;
    Y,T,a,B=i,O,A,M;
else
    Y,T,a,B=i,O,A,M;
end;
local function i()local O=m(Y,h(Y,11));
O,Y,T,a=m(O,b(O,8)),T,a,B;
local h=m(m(B,b(B,19)),O);
B=h;
return h;
end;
return i;
end;
local function h(i,Y)local O,T=x(i),#Y;
if buffer and buffer.fromstring then
    local x,A=buffer.fromstring(Y),0;
    while A+4<=T do
        buffer.writeu32(x,A,m(buffer.readu32(x,A),O()));
        A+=4;
    end;
    if A<T then
        local M,a=O(),0;
        while A+a<T do
            buffer.writeu8(x,A+a,m(buffer.readu8(x,A+a),K(b(M,a*8),255)));
            a+=1;
        end;
    end;
    return buffer.tostring(x);
end;
local x,A,M={},1,0;
while A<=T do
    i=O();
    for O=0,3,1 do
        if A+O<=T then
            M+=1;
            x[M]=o(m(S(Y,A+O),K(b(i,O*8),255)));
        else
        end;
    end;
    A=A+4;
end;
return G(x);
end;
local function b(K)local o,G,i=#K,1,608135816;
while G+7<=o do
    local Y,O,T,x,A,M,a,B=S(K,G,G+7);
    i=m(j(m(m(j(m(m(j(m(m(j(m(m(j(m(m(j(m(m(j(m(m(j(m(i,Y),7),2654435769),O),7),2654435769),T),7),2654435769),x),7),2654435769),A),7),2654435769),M),7),2654435769),a),7),2654435769),B),7),2654435769);
    G=G+8;
end;
while G<=o do
    i=m(j(m(i,S(K,G)),7),2654435769);
    G=G+1;
end;
return i;
end;
return{decode=function(m)if type(m)~="string"then return nil;
elseif #m<11 then
    return nil;
end;
local j;
if S(m,1)~=83 then
    j=p(m);
    if type(j)~="string"then return nil;
elseif #j<11 then
    return nil;
end;
else
    j=m;
end;
if S(j,1)~=83 then
    return nil;
end;
m=S(j,2);
if m~=1 then
    if m~=2 then
        return nil;
    end;
end;
local K,o,G,i=S(j,7,10);
m=h(t(j,3,6),t(j,11));
if b(m)~=i*16777216+G*65536+o*256+K then
    return nil;
end;
return m;
end
};
end;
D.ae=function()local m,j,h=D.load("b"),D.load("q"),D.load("a");
local b=D.load("c");
local K=D.load("ad");
local S=j.notify;
local o=m.sounds;
local t=m.content;
local G=m.http;
local i=m.custom_asset;
local Y=string.format;
local O=string.match;
local T=string.gsub;
local x,p,A,M,a,B,N,I,R,n,E,d,w,P,r=math.random,{primordial=true,neverlose=true,sparkle=true,["mc bow"]=true,skeet=true,["break"]=true,rust=true},{hentai="hentai1"},{"shitaroebet/","assets/","khen_juju/assets/","khen_juju/custom/","sounds/","","shitaro_sounds/"},{".ogg",".mp3",".wav",""},{},{},{},{},{hit=0,kill=0},{},{};
local L,Z,X=false,false,true;
local function q(U)if type(U)~="string"then return nil;
elseif  U==""then return nil;
end;
local z,J=pcall(G.JSONDecode,G,U);
if z then
    if type(J)=="table"then if type(J.f)=="table"then return J;
end;
end;
end;
return nil;
end;
local function G()if P then
    local U=P;
    return U;
end;
local U=K.decode(b.asset("b53227f0da.png"));
if type(U)~="string"then return nil;
elseif  U==""then return nil;
end;
local z,J,y={},{},0;
for f in U:gmatch("([^\10]+)")do
    local U,k,g,Q=O(f,"^(.-)\9(.-)\9(%d+)\9(%a+)$");
    f=tonumber(g);
    if U then
        if U~=""then if k then
            if k~=""then if f then
                if f>0 then
                    z[U]={srv=k,size=f,kind=Q};
                    if Q~="data"then g=y+1;
                    J[g]=U;
                    y=g;
                else
                end;
            else
            end;
        else
        end;
    else
    end;
else
end;
else
end;
else
end;
end;
if not(next(z))then
    return nil;
end;
table.sort(J);
P,r=z,J;
return z;
end;
local function U()local z=G();
if z then
    local J,y={},#r;
    for f=1,y,1 do
        local y=r[f];
        J[f]={n=y,s=z[y].size};
    end;
    return J;
end;
if w then
    z=w;
    return z.f;
end;
w=q(b.asset("index"));
z=w and w.f or{};
return z;
end;
local function q(z)local J=G();
if J then
    local y=J[z];
    return y and y.size or nil;
end;
J=w and w.f or U();
for y=1,#J,1 do
    local f=J[y];
    if type(f)=="table"then if f.n==z then
        return f.s;
    end;
end;
end;
return nil;
end;
local function z(J)local y=Instance.new("Sound");
y.SoundId=J;
local J;
local function f(k,k)J=k;
end;
pcall(t.PreloadAsync,t,{y},f);
pcall(y.Destroy,y);
f=J==Enum.AssetFetchStatus.Success;
return f;
end;
local function J(y)if type(delfile)~="function"then return false;
end;
return pcall(delfile,y)==true;
end;
local function y(f,k,g)if type(i)~="function"then return nil;
elseif  type(writefile)~="function"then return nil;
end;
local Q=O(f,"(%.%w+)$")or".ogg";
f=Y("%s_%08x%08x%s",g,x(0,268435455),x(0,268435455),Q);
if not(pcall(writefile,f,k))then
    return nil;
end;
Q,g=pcall(i,f);
if Q then
    if type(g)~="string"then J(f);
    return nil;
elseif  g==""then J(f);
return nil;
end;
else
    J(f);
    return nil;
end;
z(g);
if L then
else
    if Z then
    else
        L=true;
        if J(f)then
            if z(g)then
                return g;
            end;
            Z=true;
            if not(pcall(writefile,f,k))then
                return nil;
            end;
            local Y,x=pcall(i,f);
            if Y then
                if type(x)~="string"then return nil;
            elseif  x==""then return nil;
        end;
    else
        return nil;
    end;
    z(x);
    g=x;
else
    Z=true;
end;
end;
end;
if Z then
    d[#d+1]=f;
elseif  not(J(f))then
    d[#d+1]=f;
end;
return g;
end;
local function Y(x)local L=E[x];
if L then
    return L;
end;
L=G();
local G=L and L[x];
L=b.asset(G and G.srv or x);
if type(L)~="string"then return nil;
elseif  L==""then return nil;
end;
if G then
    L=K.decode(L);
    if type(L)~="string"then return nil;
elseif #L~=G.size then
    return nil;
end;
else
    local b=q(x);
    if type(b)=="number"then if b>0 then
        if#L~=b then
            return nil;
        end;
    end;
end;
end;
G=y(x,L,"shv");
if G then
    E[x]=G;
end;
return G;
end;
local function b(K)if type(isfile)~="function"then return false;
end;
local G,x=pcall(isfile,K);
return G and x==true;
end;
local function K(G)if b(G)then
    if type(readfile)~="function"then return nil;
end;
else
    return nil;
end;
local x,L=pcall(readfile,G);
if x then
    if type(L)~="string"then return nil;
elseif  L==""then return nil;
end;
else
    return nil;
end;
return y(G,L,"shitaro_snd");
end;
local function G(x)local L=A[x]or x;
for Z=1,#M,1 do
    for q=1,#a,1 do
        x=K(M[Z]..L..a[q]);
        if x then
            return x;
        end;
    end;
end;
return nil;
end;
local function K(x)local M,a=A[x]or x,U();
for A=1,#a,1 do
    x=a[A];
    A=type(x)=="table"and x.n;
    if type(A)=="string"then local x,a=O(A,"^([^/]+)(%.[^%.]+)$");
    if x==M then
        if a==".mp3"then local x=Y(A);
        if x then
            return x;
        end;
    elseif  a==".wav"then local x=Y(A);
    if x then
        return x;
    end;
elseif  a==".ogg"then local x=Y(A);
if x then
    return x;
end;
end;
end;
end;
end;
return nil;
end;
local function Y(x)if N[x]~=nil then
    return N[x];
end;
if not(p[x])then
    N[x]=false;
    return false;
end;
local p="shitaro_sounds/"..x..".ogg";
if b(p)then
    N[x]=true;
    return true;
end;
if type(isfolder)~="function"then N[x]=false;
return false;
elseif  type(makefolder)~="function"then N[x]=false;
return false;
end;
if not(pcall(function()if not(isfolder("shitaro_sounds/"))then
    makefolder("shitaro_sounds/");
end;
end))then
    N[x]=false;
    return false;
end;
local b="https://github.com/khenn791/lmao/raw/refs/heads/main/"..T(x," ","%%20")..".ogg";
local A,M=pcall(game.HttpGet,game,b);
if A then
    if type(M)~="string"then return false;
elseif #M<256 then
    return false;
elseif  type(writefile)~="function"then return false;
end;
else
    return false;
end;
if pcall(writefile,p,M)then
    N[x]=true;
    return true;
end;
return false;
end;
local function b(x)local p=B[x];
if p then
    return p;
end;
if type(writefile)~="function"then return nil;
elseif  type(i)~="function"then return nil;
end;
p=G(x)or K(x);
p=p or(if Y(x)then
    (G(x))
else
    p);
    if p then
        B[x]=p;
    end;
    return p;
end;
local function K(G)R[G]=nil;
if G then
    pcall(G.Destroy,G);
end;
end;
local function G(i)if not(X)then
    return nil;
end;
local Y=S.sounds[i];
if not(Y)then
    return nil;
end;
local x=b(Y.name);
if not(x)then
    local b=I[i];
    I[i]=nil;
    if b then
        pcall(b.Destroy,b);
    end;
    return nil;
end;
local b=I[i];
if b then
    if b.Parent then
        if b.SoundId==x then
            b.Volume=Y.vol;
            return b;
        end;
    end;
end;
if b then
    pcall(b.Destroy,b);
end;
local b=Instance.new("Sound");
b.SoundId=x;
b.Volume=Y.vol;
b.Looped=false;
b.Parent=o;
I[i]=b;
h.spawn(function()if X then
    if b.Parent then
        pcall(t.PreloadAsync,t,{b});
    end;
end;
end);
return b;
end;
local function b(t,i)if X then
    if t then
        if not(t.Parent)then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
local Y=t:Clone();
Y.Volume=i;
Y.Looped=false;
Y.PlayOnRemove=false;
Y.TimePosition=0;
Y.Parent=o;
R[Y]=true;
local function o()if not(R[Y])then
    return;
end;
R[Y]=nil;
pcall(Y.Destroy,Y);
end;
Y.Ended:Once(o);
task.delay(5,o);
Y:Play();
end;
local o={prepare=function(t,i)if not(X)then
    return;
end;
local Y=S.sounds[t];
if not(Y)then
    return;
end;
local x=G(t);
if i then
    if x then
        b(x,Y.vol);
    end;
end;
end,play=function(t)if not(X)then
    return;
end;
local i=S.sounds[t];
if not i or not S.master[t]then
    return;
elseif  not(i.on)then
    return;
end;
local S=os.clock();
if S-(n[t]or 0)<0.05 then
    return;
end;
local Y=I[t];
if not(Y)then
    h.spawn(function()local x=G(t);
    if x then
        if X then
            n[t]=os.clock();
            b(x,i.vol);
        end;
    end;
end);
return;
end;
n[t]=S;
b(Y,i.vol);
end,unload=function()X=false;
for b,S in I,nil,nil do
    I[b]=nil;
    pcall(S.Destroy,S);
end;
for b in R,nil,nil do
    K(b);
end;
for b=#d,1,-1 do
    J(d[b]);
    d[b]=nil;
end;
table.clear(B);
table.clear(N);
table.clear(E);
P,r,w=nil,nil,nil;
end
};
h.teardown(o.unload);
if type(listfiles)=="function"and type(delfile)=="function"then j,m=pcall(listfiles,"");
if j and type(m)=="table"then for j=1,#m,1 do
    local b=tostring(m[j]);
    j=O(T(b,"\\","/"),"([^/]+)$");
    if j then
        if O(j,"^shitaro_snd_%x+")then
            pcall(delfile,b);
        elseif  O(j,"^shv_%x+")then
            pcall(delfile,b);
        end;
    end;
end;
end;
end;
h.spawn(function()o.prepare("hit",false);
o.prepare("kill",false);
end);
return o;
end;
D.af=function()local m=D.load("b");
local j,h=D.load("q"),D.load("a");
local b=D.load("h");
local K=D.load("g");
local S,o,t=D.load("j"),D.load("e"),D.load("ab");
local G=D.load("ac");
local i=D.load("aa");
local Y=D.load("ae");
local O=j.notify;
local j=m.lp;
local T=m.workspace;
local x=m.players;
local p=S.char_resolver;
local A=S.remotes;
local M=S.inventory;
local a=S.weapon_props;
local S=o.lib;
local o=string.format;
local B=string.lower;
local N=math.floor;
local I=math.max;
local R,n,E,d,w,P,r,L,Z,X=math.clamp,{Head="head",UpperTorso="chest",Torso="chest",LowerTorso="stomach",LeftUpperArm="left arm",LeftLowerArm="left arm",LeftHand="left arm",RightUpperArm="right arm",RightLowerArm="right arm",RightHand="right arm",LeftUpperLeg="left leg",LeftLowerLeg="left leg",LeftFoot="left leg",RightUpperLeg="right leg",RightLowerLeg="right leg",RightFoot="right leg"},{},{},true,true,false,false;
local function q(U)if not(U)then
    return"body";
end;
return n[U]or B(tostring(U));
end;
local function B(n,U,z)pcall(S.notify,S,n,U,z);
end;
local function S(n)if n then
    if typeof(n)~="Instance"then return nil,nil;
end;
else
    return nil,nil;
end;
local U=n;
while U and not U:IsA("Model")do
    U=U.Parent;
end;
if not(U)then
    return nil,nil;
end;
local z=x:GetPlayerFromCharacter(U);
z=z or(if p then
    if type(p.getPlayerFromCharacter)=="function"then p.getPlayerFromCharacter(U)
else
    z
else
    z);
    if z then
    else
        local J,y=b.all();
        for b=1,y,1 do
            if J[b].Character==U or J[b].Name==U.Name then
                z=J[b];
                break;
            end;
        end;
    end;
    return z,n;
end;
local function b(n)local U=n and n.Character;
if not(U)then
    return nil;
end;
n=U:FindFirstChild("HumanoidRootPart")or U.PrimaryPart or U:FindFirstChild("Head");
if n then
    if n:IsA("BasePart")then
        return n.Position;
    end;
end;
local n,z=pcall(U.GetPivot,U);
if n then
    if typeof(z)=="CFrame"then return z.Position;
end;
end;
return nil;
end;
local function n(U)if T:GetAttribute("Gamemode")=="Deathmatch"then return true;
end;
if T:GetAttribute("VIPFriendlyFireEnabled")==true then
    return true;
end;
local T,z=j:GetAttribute("Team"),U:GetAttribute("Team");
if T~=nil then
    if z~=nil then
        if T==z then
            return false;
        end;
    end;
end;
return true;
end;
local T={};
local function U(z,J,y,f)if y<=0 then
    return;
end;
B(o("hit {%s} in the {%s} for {%d} damage (%d health left)",z.DisplayName or z.Name,q(J),N(y+0.5),I(0,N(f+0.5))),nil,3);
end;
T.from_packet=function()end;
local function q(z)if z=="Head"then return"Head";
elseif  z=="UpperTorso"then return"Torso";
elseif  z=="LowerTorso"then return"Torso";
elseif  z=="Torso"then return"Torso";
elseif  z=="HumanoidRootPart"then return"Torso";
elseif  z=="LeftUpperArm"then return"Arms";
elseif  z=="LeftLowerArm"then return"Arms";
elseif  z=="LeftHand"then return"Arms";
elseif  z=="RightUpperArm"then return"Arms";
elseif  z=="RightLowerArm"then return"Arms";
elseif  z=="RightHand"then return"Arms";
else
    return"Legs";
end;
end;
local function z(J)local y=tonumber(J.VictimUserId);
if y then
    local f,k=x:GetPlayerByUserId(y)or K.key(y),type(J.HitPartName)=="string"and J.HitPartName or nil;
    local y=f and f.Character;
    return f,k and y and y:FindFirstChild(k)or nil,k;
end;
local y,f=S(J.Instance);
return y,f,f and f.Name or nil;
end;
local function S(J)if w then
    if type(J)~="table"then return;
elseif  J.Exit==true then
    return;
end;
else
    return;
end;
local y,f=O.master.hit,O.master.kill;
local k,g,Q,c,H,_,s=y and O.log.hit,y and O.fx.hit.on,y and O.screen.hit.on,y and O.marks.hit.on,y and O.sounds.hit.on,f and O.fx.kill.on,f and O.marks.kill.on;
if k then
elseif  g then
elseif  Q then
elseif  c then
elseif  H then
elseif  _ then
elseif  s then
else
    return;
end;
if tonumber(J.AttackerUserId)~=j.UserId then
    return;
end;
local F,v,u=z(J);
m.reclaim();
if F then
    if F==j then
        return;
    end;
else
    return;
end;
if not(n(F))then
    return;
end;
f=if typeof(J.Position)=="Vector3"then J.Position
else
    if v then
        if v:IsA("BasePart")then
            v.Position
        else
            nil
        else
            nil;
            if H then
                Y.play("hit");
            end;
            if _ or s then
                if f then
                    H,y=F.UserId,{position=f};
                    y.time,E[H]=os.clock(),y;
                end;
            end;
            if Q then
                G.emit("hit");
            end;
            if g then
                if f then
                    t.emit("hit",f);
                end;
            end;
            if c then
                if f then
                    i.emit("hit",f);
                end;
            end;
            if not(k)then
                return;
            end;
            Q,k=F.Character or v and v:FindFirstAncestorOfClass("Model"),M and type(M.peekCurrentEquippedForMovement)=="function"and M.peekCurrentEquippedForMovement();
            g=k and k.Properties;
            g=g or(if k then
                if k.Name then
                    if a then
                        a(k.Name)
                    else
                        g
                    else
                        g
                    else
                        g);
                        c,v=q(u),g and g.DamagePerPart;
                        _,H=type(v)=="table"and tonumber(v[c])or 25,j.Character;
                        k=H and(H.PrimaryPart or H:FindFirstChild("HumanoidRootPart")or H:FindFirstChild("Head"));
                        y=k and k.Position;
                        if y then
                            if f then
                                if g then
                                    if g.RangeModifier then
                                        v=(y-f).Magnitude;
                                        _*=(tonumber(g.RangeModifier)or 1)^I(0,v/100);
                                    else
                                    end;
                                else
                                end;
                            else
                            end;
                        else
                        end;
                        _=if J.IsWallbang then
                            if g then
                                if g.WallbangMultiplier then
                                    _*(tonumber(g.WallbangMultiplier)or 0.7)
                                else
                                    _
                                else
                                    _
                                else
                                    _;
                                    f,H=I(1,N((if c=="Head"then if J.WasHelmetHeadshot then
                                        if g then
                                            if g.ArmorPenetration then
                                                _*R(tonumber(g.ArmorPenetration)or 0.85,0.2,1)
                                            else
                                                _
                                            else
                                                _
                                            else
                                                _
                                            else
                                                if F:GetAttribute("Armor")then
                                                    if g then
                                                        if g.ArmorPenetration then
                                                            _*R(tonumber(g.ArmorPenetration)or 0.85,0.2,1)
                                                        else
                                                            _
                                                        else
                                                            _
                                                        else
                                                            _)+0.5)),d[F.UserId];
                                                            if H then
                                                            else
                                                                if p then
                                                                    if type(p.getHealth)=="function"then if Q then
                                                                        y,k=pcall(p.getHealth,Q);
                                                                        H=if y then
                                                                            if type(k)=="number"then if k>0 then
                                                                                k
                                                                            else
                                                                                H
                                                                            else
                                                                                H
                                                                            else
                                                                                H;
                                                                            else
                                                                            end;
                                                                        else
                                                                        end;
                                                                    else
                                                                    end;
                                                                    H=H or 100;
                                                                end;
                                                                _=I(0,H-f);
                                                                d[F.UserId]=_;
                                                                m.reclaim();
                                                                U(F,u,f,_);
                                                            end;
                                                            local function p(M)m.elevate(S,M);
                                                        end;
                                                        local function S(M)if P then
                                                            if type(M)~="table"then return;
                                                        end;
                                                    else
                                                        return;
                                                    end;
                                                    local a=O.master.kill;
                                                    local N,I,R,n,q=a and O.log.kill,a and O.fx.kill.on,a and O.screen.kill.on,a and O.marks.kill.on,a and O.sounds.kill.on;
                                                    if N then
                                                    elseif  I then
                                                    elseif  R then
                                                    elseif  n then
                                                    elseif  q then
                                                    else
                                                        return;
                                                    end;
                                                    if tonumber(M.Killer)~=j.UserId then
                                                        return;
                                                    end;
                                                    if q then
                                                        Y.play("kill");
                                                    end;
                                                    if R then
                                                        G.emit("kill");
                                                    end;
                                                    q=tonumber(M.Victim);
                                                    R,a=q and(x:GetPlayerByUserId(q)or K.key(q));
                                                    if I or n then
                                                        local K=q and E[q];
                                                        a=if K then
                                                            if type(K.time)=="number"then if os.clock()-K.time<=2.5 then
                                                                K.position
                                                            else
                                                                a
                                                            else
                                                                a
                                                            else
                                                                a;
                                                                a=a or(if typeof(M.DeathPosition)=="Vector3"then M.DeathPosition
                                                            else
                                                                a)or(b(R));
                                                            else
                                                            end;
                                                            if I then
                                                                if a then
                                                                    t.emit("kill",a);
                                                                end;
                                                            end;
                                                            if n then
                                                                if a then
                                                                    i.emit("kill",a);
                                                                end;
                                                            end;
                                                            if q then
                                                                E[q]=nil;
                                                            end;
                                                            if not(N)then
                                                                return;
                                                            end;
                                                            local b,K,t=R and(R.DisplayName or R.Name)or"player "..tostring(M.Victim),{},0;
                                                            local function G(i,Y)if i then
                                                                t+=1;
                                                                K[t]=Y;
                                                            end;
                                                        end;
                                                        G(M.Headshot,"headshot");
                                                        G(M.NoScope,"no-scope");
                                                        G(M.Wallbang,"wallbang");
                                                        G(M.Blind,"blind");
                                                        G(M.Smoke,"smoke");
                                                        G(M.Jump,"jump");
                                                        if q then
                                                            d[q]=100;
                                                        end;
                                                        N=o("killed {%s} with {%s}",b,tostring(M.Weapon or"?"));
                                                        N=if t>0 then
                                                            N..o(" ({%s})",table.concat(K,", ",1,t))
                                                        else
                                                            N;
                                                            B(N,nil,4);
                                                        end;
                                                        local function b(K)m.elevate(S,K);
                                                    end;
                                                    local function m(K,S)if type(K)~="table"then return nil;
                                                elseif  type(K.Listen)~="function"then return nil;
                                            end;
                                            local o,t=pcall(K.Listen,S);
                                            if o then
                                                if type(t)=="function"then return t;
                                            end;
                                        end;
                                        return nil;
                                    end;
                                    T.start=function()if r then
                                        return;
                                    elseif  not(w)then
                                        return;
                                    end;
                                    r=true;
                                    local function K(S)if w then
                                        if S==j then
                                            return;
                                        end;
                                    else
                                        return;
                                    end;
                                    local function j()d[S.UserId]=100;
                                end;
                                if S.Character then
                                    j();
                                end;
                                h.adopt(S.CharacterAdded:Connect(j));
                            end;
                            local j=x:GetPlayers();
                            for S=1,#j,1 do
                                K(j[S]);
                            end;
                            h.adopt(x.PlayerAdded:Connect(K));
                            h.spawn(function()if w then
                                if not(A)then
                                    return;
                                end;
                            else
                                return;
                            end;
                            local j=m(A.VFX and A.VFX.CreateImpact,p);
                            if j then
                                if w then
                                    Z=h.adopt(j);
                                else
                                    pcall(j);
                                end;
                            end;
                        end);
                        if L then
                            return;
                        end;
                        L=true;
                        h.spawn(function()if P then
                            if not(A)then
                                return;
                            end;
                        else
                            return;
                        end;
                        local j=m(A.UI and A.UI.UIPlayerKilled,b);
                        if j then
                            if P then
                                X=h.adopt(j);
                            else
                                pcall(j);
                            end;
                        end;
                    end);
                end;
                T.unload=function()w,P=false,false;
                table.clear(d);
                table.clear(E);
                Z,X=nil,nil;
            end;
            h.teardown(T.unload);
            return T;
        end;
        D.ag=function()local m=D.load("q").white;
        return{on=false,team_check=true,boxes={head=true,chest=true},prefer="head",auto_shoot=false,auto_scope=false,auto_wall=false,wallbang=false,wall_power=3,magic=false,auto_revolver=false,auto_switch=false,double_tap=false,rapid=false,no_recoil=false,no_spread=false,insta_reload=false,min_damage=0,wall_min_damage=0,fov=8,draw_fov=false,fov_col=m,fov_grad=false,fov_col2=m,fov_fill=false,fov_fill_col=m,fov_fill_grad=false,fov_fill_col2=m,multipoint=false,origin_shift=0,head_size=65,chest_size=60,stomach_size=60,arms_size=55,legs_size=55,reg_hits=0,reg_miss=0,reg_lead=0};
    end;
    D.ah=function()local m,j=D.load("b"),D.load("a");
    local h=m.lp;
    local b=m.http;
    local K=os.clock;
    local S=math.max;
    local o=math.min;
    local t=string.lower;
    local G=string.find;
    local i=table.remove;
    local Y=m.weak();
    local O,T=m.weak(),0.15;
    local m,x=-1,{};
    local function p(A)if A-m<0.25 then
        local M=T;
        return M;
    end;
    m=A;
    local m,A=pcall(h.GetNetworkPing,h);
    local M,a=if m then
        if type(A)=="number"then if A==A then
            if A>0 then
                A
            else
                0.05
            else
                0.05
            else
                0.05
            else
                0.05,tonumber(h:GetAttribute("Ping"));
                M=if a then
                    if a==a then
                        if a>0 then
                            if a<2000 then
                                if a/1000>M then
                                    a/1000
                                else
                                    M
                                else
                                    M
                                else
                                    M
                                else
                                    M
                                else
                                    M;
                                    T=o(M,1);
                                    A=T;
                                    return A;
                                end;
                                x.pending=function(m,h)local o=O[m];
                                if not(o)then
                                    return 0;
                                end;
                                local T,A=o.shots,o.hp;
                                o.hp=h;
                                if h>A+0.01 then
                                    table.clear(T);
                                    return 0;
                                end;
                                o=K();
                                m=p(o);
                                local p,M,a=o-(m*1.25+0.08),h<A-0.01 and o-m*0.8 or nil,0;
                                for h=#T,1,-1 do
                                    m=T[h];
                                    if m.t<=p or M and m.t<=M then
                                        i(T,h);
                                    else
                                        a+=m.dmg;
                                    end;
                                end;
                                return a;
                            end;
                            x.reserve=function(m)local h,o=m and m.char,tonumber(m and m.dmg);
                            if h then
                                if o then
                                    if o<=0 then
                                        return;
                                    end;
                                else
                                    return;
                                end;
                            else
                                return;
                            end;
                            m=h:GetAttribute("Health");
                            if typeof(m)~="number"then return;
                        elseif  m<=0 then
                            return;
                        end;
                        local T=O[h];
                        if T then
                        else
                            T={hp=m,shots={}};
                            O[h]=T;
                        end;
                        m=T.shots;
                        m[#m+1]={t=K(),dmg=o};
                        if#m>64 then
                            i(m,1);
                        end;
                    end;
                    x.armor=function(m)if not(m)then
                        return 0,false;
                    end;
                    local h,K=m:GetAttribute("Armor"),m.Character;
                    local o,i=K and K:GetAttribute("Armor")or nil,m:GetAttribute("Helmet");
                    i=if i==nil then
                        (m:GetAttribute("HasHelmet"))
                    else
                        i;
                        K=Y[m];
                        if K then
                            if K.raw==h then
                                if K.char_armor==o then
                                    if K.helmet_flag==i then
                                        return K.health,K.helmet;
                                    end;
                                end;
                            end;
                        end;
                        local T,p=0,i==true;
                        if type(h)=="number"then T=(S(0,h));
                    else
                        if type(h)=="string"then local A,M=pcall(b.JSONDecode,b,h);
                        if A then
                            if type(M)=="table"then K=S(0,tonumber(M.Health)or 0);
                            p=p or M.Helmet==true;
                            p=if G(t(tostring(M.Type or"")),"helmet",1,true)then
                                true
                            else
                                p;
                                T=K;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                end;
                T=if T<=0 then
                    if type(o)=="number"then S(0,o)
                else
                    T
                else
                    T;
                    Y[m]={raw=h,char_armor=o,helmet_flag=i,health=T,helmet=p};
                    return T,p;
                end;
                x.effective_armor=function(m)return x.armor(m);
            end;
            x.clear=function()for m in Y,nil,nil do
                Y[m]=nil;
            end;
            for m in O,nil,nil do
                O[m]=nil;
            end;
        end;
        j.teardown(x.clear);
        return x;
    end;
    D.ai=function()return{groups={head={"Head"},chest={"UpperTorso"},stomach={"LowerTorso"},arms={"LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand"},legs={"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"}},order={"head","chest","stomach","arms","legs"},damage_key={Head="Head",UpperTorso="Torso",LowerTorso="Torso",LeftUpperArm="Arms",RightUpperArm="Arms",LeftLowerArm="Arms",RightLowerArm="Arms",LeftHand="Arms",RightHand="Arms",LeftUpperLeg="Legs",RightUpperLeg="Legs",LeftLowerLeg="Legs",RightLowerLeg="Legs",LeftFoot="Legs",RightFoot="Legs"},group_of={Head="head",UpperTorso="chest",LowerTorso="stomach",LeftUpperArm="arms",RightUpperArm="arms",LeftLowerArm="arms",RightLowerArm="arms",LeftHand="arms",RightHand="arms",LeftUpperLeg="legs",RightUpperLeg="legs",LeftLowerLeg="legs",RightLowerLeg="legs",LeftFoot="legs",RightFoot="legs"},size_key={head="head_size",chest="chest_size",stomach="stomach_size",arms="arms_size",legs="legs_size"},teams={["Counter-Terrorists"]=true,Terrorists=true}};
end;
D.aj=function()local m,j,h=D.load("b"),D.load("ai"),D.load("ag");
local b=D.load("ah");
local K=D.load("p");
local S=m.lp;
local o=m.workspace;
local t=m.players;
local G=j.teams;
local j=os.clock;
local i=m.weak();
local Y,O=m.weak(),{};
local function m(T)local x=Y[T];
if x then
else
    x={stamp=0,shield_stamp=0,shield=false,player=nil,ok=false,root=nil};
    Y[T]=x;
end;
return x;
end;
O.part=function(Y,T)local x=i[Y];
if x then
else
    x={};
    i[Y]=x;
end;
local i=x[T];
if i then
    if i.Parent==Y then
        return i;
    end;
end;
i=Y:FindFirstChild(T);
i=i and(if i:IsA("BasePart")then
    i
else
    nil);
    x[T]=i;
    return i;
end;
O.shielded=function(i)local Y,T=m(i),j();
if T<Y.shield_stamp then
    return Y.shield;
end;
local x=i:FindFirstChildWhichIsA("ForceField",true)~=nil;
Y.shield_stamp=T+0.1;
Y.shield=x;
return x;
end;
O.alive=function(i)if i then
    if not(i:IsDescendantOf(o))then
        return false;
    end;
else
    return false;
end;
if i:GetAttribute("Dead")~=false then
    return false;
end;
local Y=i:GetAttribute("Health");
return typeof(Y)=="number"and Y>0;
end;
local function i(Y,T,x)if T:GetAttribute("Dead")~=false then
    return false;
elseif  T:GetAttribute("Invincible")==true then
    return false;
end;
if Y:GetAttribute("Invincible")==true then
    return false;
elseif  Y:GetAttribute("Dead")==true then
    return false;
end;
local p=T:GetAttribute("Health");
if typeof(p)~="number"then return false;
elseif  p<=0 then
    return false;
end;
local A=j();
if A>=x.shield_stamp then
    x.shield_stamp=A+0.1;
    x.shield=T:FindFirstChildWhichIsA("ForceField",true)~=nil;
end;
if x.shield then
    return false;
end;
if p-b.pending(T,p)<=0 then
    return false;
end;
p=O.part(T,"HumanoidRootPart");
if not p then
    return false;
end;
if not(O.part(T,"Head"))then
    return false;
end;
if not(O.part(T,"UpperTorso"))then
    return false;
end;
if not(O.part(T,"LowerTorso"))then
    return false;
end;
if h.team_check then
    A,T=S:GetAttribute("Team"),Y:GetAttribute("Team");
    if A then
        if not T then
            return false;
        end;
    else
        return false;
    end;
    if G[A]then
        if not(G[T])then
            return false;
        end;
    else
        return false;
    end;
    if o:GetAttribute("Gamemode")~="Deathmatch"then if A==T then
        return false;
    end;
end;
end;
return true,p;
end;
O.valid=function(h,b)if h then
    if h==S then
        return false;
    elseif  h.Parent~=t then
        return false;
    elseif  b then
    else
        return false;
    end;
else
    return false;
end;
if not(K.armed(h,b))then
    if h.Character~=b then
        return false;
    elseif  not(b:IsDescendantOf(o))then
        return false;
    end;
end;
local K,S=m(b),j();
if K.player==h then
    if S<K.stamp then
        return K.ok,K.root;
    end;
end;
local m,j=i(h,b,K);
K.stamp=S+0.005;
K.player=h;
K.ok=m;
K.root=j;
return m,j;
end;
return O;
end;
D.ak=function()local m,j,h,b,K,S=D.load("b"),D.load("f"),D.load("a"),D.load("j"),D.load("L"),D.load("ag");
local o=D.load("aj");
local t=m.lp;
local G=m.workspace;
local i,Y=m.storage,K.probe;
local O=K.through;
local T=j.copy_with;
local x=j.trim;
local p=math.sqrt;
local A=math.abs;
local M,M,M=math.max,math.min,{on=false,power=1,step=0.015625,ticks=2,gravity=60,max_speed=262.5,ground_speed=24.375,measured=0};
local a=m.weak();
local B,N;
local I=-1;
m,j=i:FindFirstChild("MovementV2"),b.kinematics;
if m then
    i=m:FindFirstChild("Config");
    if i then
        if i:IsA("ModuleScript")then
            local R,n=pcall(require,i);
            K=R and type(n)=="table"and n.Default or nil;
            if type(K)=="table"then R=K.SimulationHz;
            if type(R)=="number"then if R>=20 then
                if R<=240 then
                    M.step=1/R;
                end;
            end;
        end;
        n=K.RenderInterpolationTicks;
        if type(n)=="number"then if n>=0 then
            M.ticks=n;
        end;
    end;
end;
end;
end;
local K=m:FindFirstChild("Simulation");
i=K and(K:FindFirstChild("Config"));
if i then
    if i:IsA("ModuleScript")then
        local R,n=pcall(require,i);
        K=R and type(n)=="table"and n.Default or nil;
        if type(K)=="table"then R=K.Gravity;
        if type(R)=="number"then if R>0 then
            M.gravity=R;
        end;
    end;
    n=K.MaxVelocity;
    if type(n)=="number"then if n>0 then
        M.max_speed=n;
    end;
end;
local i=K.MaxBaseMoveSpeed;
if type(i)=="number"then if i>0 then
    M.ground_speed=i*1.25;
end;
end;
end;
end;
end;
end;
m=b.char_velocity;
if type(m)=="function"then B=m;
else
    if j and type(j.getVelocity)=="function"then local m=j.getVelocity;
    B=function(b)return m(b,b.PrimaryPart);
end;
else
end;
end;
if j then
    if type(j.isOnGround)=="function"then local m=j.isOnGround;
    N=m;
else
end;
else
end;
local m,j,b,K,i=B,N,{},{},{};
local B=RaycastParams.new();
B.FilterType=Enum.RaycastFilterType.Include;
B.IgnoreWater=false;
B.CollisionGroup="Bullet";
local N=RaycastParams.new();
N.FilterType=Enum.RaycastFilterType.Exclude;
N.IgnoreWater=false;
N.CollisionGroup="Bullet";
local R=RaycastParams.new();
R.FilterType=Enum.RaycastFilterType.Exclude;
R.IgnoreWater=false;
R.CollisionGroup="Bullet";
M.lead=function()local n=I;
if n~=M.power then
    I=M.power;
    S.reg_hits=0;
    S.reg_miss=0;
    S.reg_lead=0;
end;
if not(M.on)then
    return 0;
end;
n=tonumber(M.power);
if n then
    if n~=n then
        return 0;
    elseif  A(n)<0.001 then
        return 0;
    end;
else
    return 0;
end;
local S=t:GetNetworkPing();
S=if type(S)~="number"then 0.05
else
    if S~=S then
        0.05
    else
        if S<=0 then
            0.05
        else
            if S>1 then
                1
            else
                S;
                M.measured=S;
                local t=S*n;
                if t~=t then
                    return 0;
                elseif  A(t)<0.001 then
                    return 0;
                end;
                if t>2 then
                    return 2;
                end;
                if t<-2 then
                    return-2;
                end;
                return t;
            end;
            M.filter=function(S,t)return T(b,S,t);
        end;
        local function S(t,T)local I=o.part(t,"HumanoidRootPart");
        if not(I)then
            return T;
        end;
        local n=o.part(t,"LeftFoot")or o.part(t,"RightFoot");
        local E,d=if n then
            n.Position.Y-n.Size.Y*0.5
        else
            I.Position.Y-I.Size.Y*0.5-2,-T.Y;
            i[1]=t;
            x(i,1);
            N.FilterDescendantsInstances=i;
            n=G:Raycast(I.Position,Vector3.new(0,-(d+6),0),N);
            if not n then
                return T;
            end;
            t=E-n.Position.Y;
            t=if t~=t then
                0
            else
                if t<0 then
                    0
                else
                    t;
                    if d<=t then
                        return T;
                    end;
                    return Vector3.new(T.X,-t,T.Z);
                end;
                local function t(T)local N=o.part(T,"HumanoidRootPart");
                if not(N)then
                    return Vector3.zero;
                end;
                local I,n,E=os.clock(),N.Position,a[T];
                if not(E)then
                    a[T]={pos=n,time=I,vel=Vector3.zero};
                    return Vector3.zero;
                end;
                T=I-E.time;
                if T<0.008 then
                    return E.vel;
                end;
                if T>0.5 then
                    E.pos=n;
                    E.time=I;
                    E.vel=Vector3.zero;
                    return Vector3.zero;
                end;
                N=(n-E.pos)/T;
                E.pos=n;
                E.time=I;
                T,I=N.X,N.Z;
                n=p(T*T+I*I);
                if n~=n then
                    N=Vector3.zero;
                else
                    if n>M.ground_speed then
                        local p=M.ground_speed/n;
                        N=Vector3.new(T*p,N.Y,I*p);
                    else
                    end;
                end;
                n=N.Y;
                N=if n~=n then
                    Vector3.zero
                else
                    if n>M.max_speed then
                        Vector3.zero
                    else
                        if n<-M.max_speed then
                            Vector3.zero
                        else
                            N;
                            E.vel=N;
                            return N;
                        end;
                        M.offset=function(T,p)if T then
                            if A(p)<0.001 then
                                return Vector3.zero;
                            end;
                        else
                            return Vector3.zero;
                        end;
                        local a=if m then
                            (m(T))
                        else
                            nil;
                            if typeof(a)~="Vector3"or a.Magnitude<0.05 then
                                local m=o.part(T,"HumanoidRootPart");
                                a=m and m.AssemblyLinearVelocity or nil;
                            else
                            end;
                            a=if typeof(a)~="Vector3"then t(T)
                        else
                            if a.Magnitude<0.05 then
                                t(T)
                            else
                                a;
                                local m=a.Magnitude;
                                if m~=m then
                                    return Vector3.zero;
                                elseif  m<0.05 then
                                    return Vector3.zero;
                                end;
                                local o,t=(if m>M.max_speed then
                                    a*(M.max_speed/m)
                                else
                                    a)*p,j and j(T)or nil;
                                    o=if t==true then
                                        Vector3.new(o.X,0,o.Z)
                                    else
                                        if t==false then
                                            if p>0 then
                                                o-Vector3.new(0,0.5*M.gravity*p*p,0)
                                            else
                                                o
                                            else
                                                o;
                                                if o.X~=o.X then
                                                    return Vector3.zero;
                                                elseif  o.Y~=o.Y then
                                                    return Vector3.zero;
                                                elseif  o.Z~=o.Z then
                                                    return Vector3.zero;
                                                end;
                                                return if o.Y<-0.05 then
                                                    S(T,o)
                                                else
                                                    o;
                                                end;
                                                local function m(j,S,o,t)local T,p,a,N,I,n,E=o:PointToObjectSpace(j),o:VectorToObjectSpace(S),t*0.5,-math.huge,0,-1,math.huge;
                                                for d=1,3,1 do
                                                    S,j,t=nil;
                                                    if d==1 then
                                                        S,j,t=T.X,p.X,a.X;
                                                    else
                                                        if d==2 then
                                                            S,j,t=T.Y,p.Y,a.Y;
                                                        else
                                                            S,j,t=T.Z,p.Z,a.Z;
                                                        end;
                                                    end;
                                                    if A(j)<1.0E-7 then
                                                        if S<-t then
                                                            return nil;
                                                        elseif  S>t then
                                                            return nil;
                                                        end;
                                                    else
                                                        local T,p,A,w=(-t-S)/j,(t-S)/j,-1,n;
                                                        if T>p then
                                                            A=1;
                                                            T,p,n=p,T,A;
                                                        else
                                                            n=A;
                                                        end;
                                                        if T>N then
                                                            N,I=T,d;
                                                        else
                                                            n=w;
                                                        end;
                                                        E=if p<E then
                                                            p
                                                        else
                                                            E;
                                                            if N>E then
                                                                return nil;
                                                            end;
                                                        end;
                                                    end;
                                                    if I==0 then
                                                        return nil;
                                                    elseif  N~=N then
                                                        return nil;
                                                    elseif  N<=0.05 then
                                                        return nil;
                                                    end;
                                                    a=if I==1 then
                                                        Vector3.new(n,0,0)
                                                    else
                                                        if I==2 then
                                                            Vector3.new(0,n,0)
                                                        else
                                                            Vector3.new(0,0,n);
                                                            return N,o:VectorToWorldSpace(a);
                                                        end;
                                                        M.hit=function(j,S,o,t,T)K[1]=o;
                                                        x(K,1);
                                                        B.FilterDescendantsInstances=K;
                                                        local p=j-t;
                                                        local A=G:Raycast(p,S*(T+1),B);
                                                        if A then
                                                            if A.Instance==o then
                                                                local G=(A.Position-p).Magnitude;
                                                                if G>0.05 then
                                                                    if G<=T+1 then
                                                                        return G,A.Normal;
                                                                    end;
                                                                end;
                                                            end;
                                                        end;
                                                        return m(j,S,o.CFrame+t,o.Size);
                                                    end;
                                                    M.path=function(m,j,S,o,t)local G,T=S-0.02,Y(m,j*S,R,t);
                                                    if T then
                                                        if not(T.instance)then
                                                            return 0,0,nil,nil;
                                                        end;
                                                    else
                                                        return 0,0,nil,nil;
                                                    end;
                                                    local Y=T.position-m;
                                                    if Y.X*j.X+Y.Y*j.Y+Y.Z*j.Z>=G then
                                                        return 0,0,nil,nil;
                                                    end;
                                                    if not(o)then
                                                        return 2,0,nil,nil;
                                                    end;
                                                    Y=O(m+j*-0.001,j*(S+0.001),o,t,nil,S);
                                                    if not Y then
                                                        return 2,0,nil,nil;
                                                    end;
                                                    T=0;
                                                    for o=1,#Y,1 do
                                                        t=Y[o];
                                                        if not(t.instance)then
                                                            break;
                                                        end;
                                                        S=t.position-m;
                                                        if S.X*j.X+S.Y*j.Y+S.Z*j.Z>=G then
                                                            break;
                                                        end;
                                                        T=o;
                                                    end;
                                                    if T==0 then
                                                        return 2,0,nil,nil;
                                                    elseif  T%2~=0 then
                                                        return 2,0,nil,nil;
                                                    end;
                                                    return 1,T*0.5,Y,T+1;
                                                end;
                                                h.teardown(function()M.on=false;
                                                x(b,0);
                                                x(K,0);
                                                x(i,0);
                                            end);
                                            return M;
                                        end;
                                        D.al=function()local m,j,h,b,K=D.load("b"),D.load("a"),D.load("j"),D.load("ai"),D.load("ag");
                                        local S=D.load("ak");
                                        local o=D.load("ah");
                                        local t=D.load("i");
                                        local G=m.storage;
                                        local i,Y,O=h.inventory,b.groups,{names={},valid={},aliases={}};
                                        O.by_props=m.weak();
                                        O.active=nil;
                                        O.weapon=nil;
                                        O.on_apply=nil;
                                        O.ui=nil;
                                        local m={pistols=1,rifles=2,snipers=3,smgs=4,shotguns=5,["machine guns"]=6,heavy=7,other=8};
                                        O.boxes=function(h)local b={};
                                        if type(h)=="table"then for T,T in h,nil,nil do
                                            if Y[T]then
                                                b[T]=true;
                                            end;
                                        end;
                                    end;
                                    return b;
                                end;
                                O.category=function(h)if type(h)~="table"then return nil;
                            end;
                            local b,Y=tostring(rawget(h,"Type")or""),tostring(rawget(h,"MuzzleType")or"");
                            if Y=="Zeus x27"then return nil;
                        end;
                        if Y=="Sniper"then return"snipers";
                    end;
                    if Y=="ShotGun"then return"shotguns";
                end;
                if Y=="MachineGun"then return"machine guns";
            end;
            if b=="Pistol"then return"pistols";
        end;
        if b=="Rifle"then return"rifles";
    end;
    if b=="SMG"then return"smgs";
end;
if b=="Heavy"then return"heavy";
end;
return"other";
end;
O.load=function()local h=G:FindFirstChild("Database");
local b=h and(h:FindFirstChild("Custom"));
h=b and(b:FindFirstChild("Weapons"));
if not h then
    return;
end;
b=h:GetChildren();
for G=1,#b,1 do
    h=b[G];
    if h:IsA("ModuleScript")then
        if h.Name~="Zeus x27"then local b,Y=pcall(require,h);
        G=b and type(Y)=="table"and Y.Class=="Weapon"and O.category(Y);
        if G then
            O.by_props[Y]=G;
            O.aliases[h.Name:lower()]=G;
            if not(O.valid[G])then
                O.valid[G]=true;
                O.names[#O.names+1]=G;
            end;
        end;
    end;
end;
end;
table.sort(O.names,function(h,b)local G,Y=m[h]or math.huge,m[b]or math.huge;
if G==Y then
    return h<b;
end;
return G<Y;
end);
end;
O.find_type=function(m)if type(m)~="table"then return nil;
end;
local h=rawget(m,"Properties");
local b=h and O.by_props[h]or nil;
b=b or(if type(h)=="table"then O.category(h)
else
    b);
    if b then
    else
        h=rawget(m,"Name");
        b=if type(h)=="string"then O.aliases[h:lower()]
    else
        b;
    end;
    if b then
        if O.valid[b]then
            return b;
        end;
    end;
    return nil;
end;
O.apply=function(m)local h=O.ui;
if not h then
    return;
end;
local function b(G)return h:get("legit."..G,m);
end;
local h,G,Y=m~=nil,K.double_tap,K.rapid;
K.on=h and b("on")or false;
K.team_check=b("team");
K.boxes=O.boxes(b("hb"));
K.prefer=b("prefer");
K.auto_shoot=h and b("auto")or false;
K.auto_scope=h and b("autoscope")==true or false;
K.auto_wall=h and b("aw")or false;
K.wallbang=false;
K.magic=false;
K.auto_revolver=h and b("autorev")or false;
K.auto_switch=h and b("autoswitch")or false;
K.double_tap=h and b("dt")or false;
K.rapid=h and b("rapid")or false;
K.no_recoil=h and b("norecoil")or false;
K.no_spread=h and b("nospread")or false;
K.insta_reload=h and b("instantreload")or false;
K.min_damage=b("mindmg");
K.wall_min_damage=b("awmindmg");
K.fov=b("fov");
K.draw_fov=h and b("dfov")or false;
K.fov_col=b("dfov_col");
K.fov_grad=b("dfov_grad");
K.fov_col2=b("dfov_col2");
K.fov_fill=b("dfov_fill");
K.fov_fill_col=b("dfov_fcol");
K.fov_fill_grad=b("dfov_fgrad");
K.fov_fill_col2=b("dfov_fcol2");
K.multipoint=h and b("multipoint")or false;
K.origin_shift=h and tonumber(b("originshift"))or 0;
K.head_size=b("headsize");
K.chest_size=b("chestsize");
K.stomach_size=b("stomachsize");
K.arms_size=b("armssize");
K.legs_size=b("legssize");
S.on=h and b("predict")==true or false;
h=tonumber(b("predict_power"));
if type(h)=="number"then if h==h then
    S.power=h/100;
else
    S.power=1;
end;
else
    S.power=1;
end;
t.aim=false;
if O.on_apply then
    O.on_apply(G,Y);
end;
end;
O.refresh=function()O.apply(O.active);
end;
O.activate=function(m)local h=O.find_type(m);
if O.weapon==m then
    if O.active==h then
        return;
    end;
end;
O.weapon=m;
O.active=h;
O.apply(h);
end;
local m;
local h=type(i)=="table"and rawget(i,"peekCurrentEquippedForMovement")or nil;
local function b()if type(h)~="function"then return nil;
end;
local K,S=pcall(h);
if K then
    if type(S)~="table"then return nil;
elseif  S.IsDestroyed then
    return nil;
elseif  not(S.IsEquipped)then
    return nil;
end;
else
    return nil;
end;
return S;
end;
O.held=function()local h=m;
if h then
    if not(h.IsDestroyed)then
        if h.IsEquipped then
            O.activate(h);
            return h;
        end;
    end;
end;
m=nil;
O.activate(nil);
return nil;
end;
O.adopt=function(h)m=h;
end;
O.ensure=function()local h=O.held();
if h then
    return h;
end;
h=b();
if h then
    m=h;
end;
O.activate(h);
return h;
end;
O.load();
j.teardown(function()m=nil;
O.weapon=nil;
O.active=nil;
O.ui=nil;
o.clear();
end);
return O;
end;
D.am=function()local m,j=D.load("b"),D.load("a");
local h=D.load("h");
local b,K=D.load("ai"),m.lp;
local S=m.workspace;
local o=m.players;
local t=b.teams;
local b,G,i,Y,O=string.lower,{},{},{},{};
local T=m.weak();
local m;
local x=false;
local p={picked=G,values=O,set=function(A)if x then
    return;
end;
local M={};
if type(A)=="table"then for a,B in A,nil,nil do
    local N=if type(a)=="string"and B==true then
        a
    else
        if type(B)=="string"then B
    else
        nil;
        B=N and i[N];
        if B then
            M[B]=true;
        end;
    end;
elseif  type(A)=="string"then local a=i[A];
if a then
    M[a]=true;
end;
end;
table.clear(G);
for A in M,nil,nil do
    G[A]=true;
end;
end
};
local function A(M,a)local B,N=b(M),b(a);
if B==N then
    return M<a;
end;
return B<N;
end;
p.refresh=function(b)table.clear(i);
table.clear(Y);
local M,a,B={},h.all();
local h,N=K:GetAttribute("Team"),S:GetAttribute("Gamemode")=="Deathmatch";
local I,R=t[h]==true,0;
for n=1,B,1 do
    local B=a[n];
    if B~=b then
        if B~=K then
            if B.Parent==o then
                if not(T[B])then
                    local b,K=j.adopt,function()p.refresh();
                end;
                T[B]=b(B:GetAttributeChangedSignal("Team"):Connect(K));
            end;
            n=B:GetAttribute("Team");
            if I and t[n]and(N or h~=n)then
                local h,b=B.UserId,B.DisplayName;
                local K,t=if b==B.Name then"@"..B.Name
            else
                b.." (@"..B.Name..")",R+1;
                O[t]=K;
                i[K]=h;
                Y[h]=K;
                M[h]=true;
                R=t;
            else
            end;
        else
        end;
    else
    end;
else
end;
end;
for h=#O,R+1,-1 do
    O[h]=nil;
end;
table.sort(O,A);
I={};
for h in G,nil,nil do
    if M[h]then
        I[#I+1]=Y[h];
    else
        G[h]=nil;
    end;
end;
if m then
    x=true;
    pcall(m.setvalues,m,O);
    pcall(m.set,m,I);
    x=false;
end;
end;
p.bind=function(h)m=h;
end;
p.unload=function()m,x=nil,false;
table.clear(G);
table.clear(i);
table.clear(Y);
table.clear(O);
end;
j.connect(S:GetAttributeChangedSignal("Gamemode"),function()p.refresh();
end);
j.connect(o.PlayerAdded,function()p.refresh();
end);
j.connect(o.PlayerRemoving,function(m)G[m.UserId]=nil;
p.refresh(m);
end);
j.teardown(p.unload);
return p;
end;
D.an=function()local m,j,h,b=D.load("b"),D.load("f"),D.load("a"),D.load("h");
local K,S,o,t=D.load("j"),D.load("L"),D.load("ai"),D.load("ag");
local G=D.load("ah");
local i=D.load("aj");
local Y=D.load("am");
local O=D.load("ak");
local T=D.load("p");
local x=D.load("M");
local p=m.lp;
local A=m.workspace;
local m=S.probe;
local M=S.through;
local a=K.ray_ignore;
local K=o.groups;
local B=o.order;
local N=o.damage_key;
local I=o.size_key;
local o=j.trim;
local j=math.clamp;
local R=math.max;
local n,n,n=math.min,math.abs,math.huge;
local E=math.cos;
local d=math.rad;
local w,w=math.floor,Vector3.zero;
local P,r=Vector3.yAxis,{};
local L=RaycastParams.new();
L.FilterType=Enum.RaycastFilterType.Exclude;
L.IgnoreWater=false;
L.CollisionGroup="Bullet";
local Z,X,q,U,z,J,y={};
local f,k,g,Q,c,H,_,s,F,v,u,V,e,l,C,W,mF,DF,jF,hF,bF,KF,SF,oF,tF={},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{};
local function GF(iF)local YF=SF[iF];
if YF~=nil then
    return YF,oF[iF];
end;
local YF,OF=G.effective_armor(iF);
SF[iF]=YF;
oF[iF]=OF;
return YF,OF;
end;
local function G(iF,YF,OF,TF,xF)local pF=N[YF];
if not(pF)then
    return 0,0;
end;
YF=xF.DamagePerPart;
if type(YF)~="table"then return 0,0;
end;
local AF=YF[pF]or 0;
if AF<=0 then
    return 0,0;
end;
YF=AF*(tonumber(xF.RangeModifier)or 1)^R(0,OF/100);
YF=if TF>0 then
    YF*(tonumber(xF.WallbangMultiplier)or 1)
else
    YF;
    AF,TF=GF(iF);
    iF=0;
    if AF>0 and(pF~="Head"or TF)then
        OF=YF*j(tonumber(xF.ArmorPenetration)or 1,0,1);
        iF=(YF-OF)*0.5;
        if iF>AF then
            iF,OF=AF,YF-AF/0.5;
        else
        end;
        YF=(R(0,OF));
    else
    end;
    return YF,iF;
end;
local function GF(iF,YF,OF)local TF=N[iF];
if not(TF)then
    return 0;
end;
iF=OF.DamagePerPart;
if type(iF)~="table"then return 0;
end;
local N=iF[TF]or 0;
if type(N)~="number"then return n;
end;
if N<=0 then
    return 0;
end;
TF=tonumber(OF.RangeModifier)or 1;
if TF~=TF then
    return n;
elseif  TF<0 then
    return n;
elseif  TF>1 then
    return n;
end;
if YF then
    iF=tonumber(OF.WallbangMultiplier)or 1;
    if iF~=iF then
        return n;
    elseif  iF<0 then
        return n;
    end;
    return N*iF;
end;
return N;
end;
local function N(iF,YF,OF)local TF=t.min_damage;
if tF then
    local xF=G(iF,tF,YF,0,OF);
    if xF>0 then
        if xF<TF then
            return xF;
        end;
    end;
end;
return TF;
end;
local function iF(YF)return(x.origin(YF));
end;
local function x(YF,OF,TF)local xF=j(tonumber(TF)or 0,0,100)/100;
if xF<=0 then
    return 0;
end;
TF=YF.Size;
local pF,AF,MF,aF,BF=R(TF.X*0.5-0.05,0)*xF,R(TF.Y*0.5-0.05,0)*xF,R(TF.Z*0.5-0.05,0)*xF,YF.CFrame,0;
if OF=="head"or OF=="chest"or OF=="stomach"then if pF>0.001 then
    mF[1]=aF:PointToWorldSpace(Vector3.new(pF,0,0));
    BF=2;
    mF[BF]=aF:PointToWorldSpace(Vector3.new(-pF,0,0));
else
end;
if AF>0.001 then
    BF+=1;
    mF[BF]=aF:PointToWorldSpace(Vector3.new(0,AF,0));
    BF+=1;
    mF[BF]=aF:PointToWorldSpace(Vector3.new(0,-AF,0));
else
end;
else
    YF=if AF>=pF and AF>=MF then
        Vector3.new(0,AF,0)
    else
        if pF>=MF then
            Vector3.new(pF,0,0)
        else
            Vector3.new(0,0,MF);
            if YF.Magnitude>0.001 then
                mF[1]=aF:PointToWorldSpace(YF);
                mF[2]=aF:PointToWorldSpace(-YF);
                BF=2;
            else
            end;
        end;
        for YF=BF+1,4,1 do
            mF[YF]=nil;
        end;
        return BF;
    end;
    local function YF(OF,TF,xF,pF,AF,MF)local aF=OF-TF;
    OF=aF.Magnitude;
    if OF<0.5 then
        return nil;
    elseif  OF>MF+5 then
        return nil;
    end;
    TF=aF/OF;
    if pF<180 then
        if xF:Dot(TF)<AF then
            return nil;
        end;
    end;
    return TF,OF;
end;
local function OF(TF,xF)local pF,AF,MF,aF,BF=not not xF.head,not not xF.chest,not not xF.stomach,not not xF.arms,not not xF.legs;
if X==TF then
    if q==pF then
        if U==AF then
            if z==MF then
                if J==aF then
                    if y==BF then
                        return Z;
                    end;
                end;
            end;
        end;
    end;
end;
X,q,U,z,J,y=TF,pF,AF,MF,aF,BF;
pF,aF={},0;
if xF[TF]then
    aF=1;
    pF[aF]=TF;
else
end;
for q=1,#B,1 do
    BF=B[q];
    if BF~=TF then
        if xF[BF]then
            q=aF+1;
            pF[q]=BF;
            aF=q;
        else
        end;
    else
    end;
end;
if aF==0 then
    pF[1]=TF;
    aF=1;
    for q=1,#B,1 do
        MF=B[q];
        if MF~=TF then
            aF+=1;
            pF[aF]=MF;
        else
        end;
    end;
else
end;
AF=0;
for B=1,aF,1 do
    TF=pF[B];
    MF=K[TF];
    Z[B]={group=TF,parts=MF,slot=AF};
    AF+=#MF;
end;
o(Z,aF);
return Z;
end;
local function K(B,q,U,z,J,y,TF,xF)local pF,AF,MF=#f,b.all();
local b,aF=0,false;
for BF=1,MF,1 do
    local MF=AF[BF];
    local AF=T.target(MF);
    if AF~=TF then
        local TF,NF=i.valid(MF,AF);
        if TF then
            local TF=NF.Position-B;
            local B=TF.Magnitude;
            if B>0.5 then
                if B-4<=J then
                    local J=U>=180;
                    J=J or(if B>0.01 then
                        q:Dot(TF/B)>=z
                    else
                        J);
                        if J then
                        else
                            if xF then
                                if xF>0 then
                                    local B=O.offset(AF,xF);
                                    if B.X~=0 or B.Y~=0 or B.Z~=0 then
                                        local U=TF+B;
                                        local B=U.Magnitude;
                                        J=if B>0.01 then
                                            q:Dot(U/B)>=z
                                        else
                                            J;
                                        else
                                        end;
                                    else
                                    end;
                                else
                                end;
                            end;
                            if J then
                                local B=b+1;
                                f[B]=MF;
                                k[B]=AF;
                                g[B]=BF;
                                Q[B]=T.ghost(AF);
                                aF=if y then
                                    if Y.picked[MF.UserId]then
                                        true
                                    else
                                        aF
                                    else
                                        aF;
                                        b=B;
                                    else
                                    end;
                                else
                                end;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                end;
                for T=b+1,pF,1 do
                    f[T]=nil;
                    k[T]=nil;
                    g[T]=nil;
                    Q[T]=nil;
                end;
                return b,aF;
            end;
            local function b(T,B,q,U)table.clear(DF);
            table.clear(jF);
            table.clear(hF);
            table.clear(bF);
            table.clear(KF);
            tF=nil;
            local z,J=#T,0;
            for y=1,z,1 do
                local TF=T[y].parts;
                y=#TF;
                for xF=1,y,1 do
                    local y=TF[xF];
                    xF=GF(y,false,B);
                    if xF>J then
                        if xF<n then
                            tF,J=y,xF;
                        else
                        end;
                    else
                    end;
                end;
            end;
            z=t.min_damage;
            z=if tF then
                if J<z then
                    J
                else
                    z
                else
                    z;
                    for J=1,#T,1 do
                        local y=T[J];
                        local tF,TF,xF=y.group==q and 1000000 or 0,-n,y.parts;
                        for q=1,#xF,1 do
                            y=xF[q];
                            local xF,pF=GF(y,false,B),-n;
                            pF=if xF>=z then
                                xF+tF+100000
                            else
                                pF;
                                q=-n;
                                if U then
                                    if t.magic then
                                    else
                                        local U,AF=if xF>=z then
                                            xF+tF
                                        else
                                            q,GF(y,true,B);
                                            q=if AF>=t.wall_min_damage then
                                                R(U,AF+tF)
                                            else
                                                U;
                                            end;
                                        else
                                        end;
                                        DF[y]=pF;
                                        jF[y]=q;
                                        hF[y]=R(pF,q);
                                        TF=R(TF,hF[y]);
                                    end;
                                    bF[J]=TF;
                                end;
                                B=-n;
                                for q=#T,1,-1 do
                                    B=R(B,bF[q]);
                                    KF[q]=B;
                                end;
                            end;
                            local function T(B,q,U,z,J,y)local tF=M(B,q,U,z,J,y);
                            if tF then
                                if#tF==0 then
                                    return nil;
                                end;
                            else
                                return nil;
                            end;
                            y=0;
                            for M=1,#tF,1 do
                                z=tF[M];
                                if z.instance then
                                    if z.instance:IsDescendantOf(J)then
                                        return z,y,tF,M;
                                    end;
                                    y=if M%2~=0 then
                                        y+1
                                    else
                                        y;
                                    else
                                    end;
                                end;
                                return nil;
                            end;
                            local function M(B,q,U)local z=q.Magnitude;
                            if z<0.25 then
                                return nil;
                            end;
                            local J=m(B,q,L,U);
                            if not(J.instance)then
                                return B+q;
                            end;
                            U=(J.position-B).Magnitude-0.3;
                            if U<0.25 then
                                return nil;
                            end;
                            return B+q*(U/z);
                        end;
                        local function B(q,U,z,J,y)local tF,GF=(q-1)*5,W[q];
                        if GF then
                            return tF,GF;
                        end;
                        local TF=Vector3.new(z.X-U.X,0,z.Z-U.Z);
                        z=nil;
                        if TF.Magnitude>0.001 then
                            TF=TF.Unit;
                            z=Vector3.new(-TF.Z,0,TF.X);
                        else
                            z=w;
                        end;
                        TF=y*0.5;
                        GF=0;
                        for xF=1,5,1 do
                            local pF=M(U,if xF==1 then
                                z*TF
                            else
                                if xF==2 then
                                    z*-TF
                                else
                                    if xF==3 then
                                        z*y
                                    else
                                        if xF==4 then
                                            z*-y
                                        else
                                            P*y,J);
                                            if pF then
                                                xF=true;
                                                for M=1,GF,1 do
                                                    if(C[tF+M]-pF).Magnitude<0.2 then
                                                        xF=false;
                                                        break;
                                                    end;
                                                end;
                                                if xF then
                                                    GF+=1;
                                                    C[tF+GF]=pF;
                                                else
                                                end;
                                            else
                                            end;
                                        end;
                                        W[q]=GF;
                                        return tF,GF;
                                    end;
                                    S={find=function(M,P,q,U)if not(t.on)then
                                        return nil;
                                    end;
                                    if M then
                                        if M.Class~="Weapon"then return nil;
                                    end;
                                else
                                    return nil;
                                end;
                                local z=A.CurrentCamera;
                                if not(z)then
                                    return nil;
                                end;
                                if not(i.alive(p.Character))then
                                    return nil;
                                end;
                                local p,A,J=P or iF(z)or z.CFrame.Position,z.CFrame.LookVector,j(t.fov,0,180);
                                local y,tF,GF,iF=E(d(J/2)),tonumber(M.Range)or 500,t.auto_wall or t.wallbang,R(tonumber(M.Penetration)or 0,0);
                                P,z=GF and iF or nil,t.prefer;
                                local R,E,d,TF,xF=OF(z,t.boxes),a(),O.lead(),0,t.magic and 0 or j(tonumber(t.origin_shift)or 0,0,20);
                                local j,a,OF=xF>=0.25,K(p,A,J,y,tF,q==true,U,d);
                                if a==0 then
                                    return nil;
                                end;
                                table.clear(SF);
                                table.clear(oF);
                                table.clear(W);
                                b(R,M,z,GF);
                                local b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,dF,wF,PF,rF,LF,ZF,XF,qF=-1,-n,n;
                                q,U=0,0;
                                for UF=1,#R,1 do
                                    local zF=R[UF];
                                    if OF then
                                        if b==1 then
                                            if K>KF[UF]then
                                                break;
                                            end;
                                        end;
                                    elseif  K>KF[UF]then
                                        break;
                                    end;
                                    UF=zF.group;
                                    local JF,yF=UF==z and 1000000 or 0,zF.parts;
                                    local fF=0;
                                    for kF=1,a,1 do
                                        local gF,QF,cF,HF=f[kF],k[kF],g[kF],Q[kF];
                                        local _F=OF and Y.picked[gF.UserId]and 1 or 0;
                                        for sF=1,#yF,1 do
                                            local FF=yF[sF];
                                            local vF=hF[FF];
                                            if vF>-n and _F>=b and(_F>b or not(K>vF))then
                                                local vF=i.part(QF,FF);
                                                if vF then
                                                    local uF=vF.Position;
                                                    local VF=uF-p;
                                                    local eF=VF.Magnitude;
                                                    if eF>=0.5 and eF<=tF+5 then
                                                        local lF,CF,WF,m7=VF/eF,cF*100+zF.slot+sF,false,false;
                                                        if t.magic then
                                                            local cF,sF=G(gF,vF.Name,eF,0,M);
                                                            if cF>=N(gF,eF,M)then
                                                                local VF=cF+JF+100000;
                                                                if _F>b or _F==b and(VF>K or VF==K and CF<pF)then
                                                                    b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,dF,wF,PF,rF,LF,ZF,XF,qF=_F,VF,CF,gF,QF,vF,UF,cF,sF,true,lF,vF,uF,-lF,vF.Material,0,nil,nil,eF,p;
                                                                else
                                                                end;
                                                            else
                                                            end;
                                                        else
                                                            if HF then
                                                                local cF,sF=O.hit(p,lF,vF,w,eF);
                                                                local VF=cF or eF;
                                                                local D7,j7,h7,b7=O.path(p,lF,VF,P,O.filter(E,QF));
                                                                if D7~=2 then
                                                                    local D7,K7=G(gF,FF,VF,j7,M);
                                                                    if D7>=(j7>0 and t.wall_min_damage or N(gF,VF,M))then
                                                                        cF=D7+JF+(j7==0 and 100000 or 0);
                                                                        if _F>b or _F==b and(cF>K or cF==K and CF<pF)then
                                                                            b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,dF,wF,PF,rF,LF,ZF,XF,qF=_F,cF,CF,gF,QF,vF,UF,D7,K7,j7==0,lF,vF,p+lF*VF,sF or-lF,vF.Material,j7,h7,b7,VF,p;
                                                                        else
                                                                        end;
                                                                    else
                                                                    end;
                                                                else
                                                                end;
                                                            else
                                                                local cF=m(p,lF*tF,L,E);
                                                                local sF=cF and cF.instance;
                                                                if sF and(sF:IsDescendantOf(QF))then
                                                                    m7=true;
                                                                    local VF=(cF.position-p).Magnitude;
                                                                    local D7,j7=G(gF,sF.Name,VF,0,M);
                                                                    if D7>=N(gF,VF,M)then
                                                                        WF=true;
                                                                        local h7=D7+JF+100000;
                                                                        if _F>b or _F==b and(h7>K or h7==K and CF<pF)then
                                                                            dF,wF=cF.position,cF.normal or w;
                                                                            b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,PF,rF,LF,ZF,XF,qF=_F,h7,CF,gF,QF,vF,UF,D7,j7,true,lF,sF,cF.material,0,nil,nil,VF,p;
                                                                        else
                                                                        end;
                                                                    else
                                                                    end;
                                                                else
                                                                    if GF and sF and(_F>b or not(K>jF[FF]))then
                                                                        fF+=1;
                                                                        c[fF]=gF;
                                                                        H[fF]=QF;
                                                                        _[fF]=vF;
                                                                        s[fF]=lF;
                                                                        F[fF]=eF;
                                                                        v[fF]=CF;
                                                                        u[fF]=jF[FF];
                                                                        V[fF]=false;
                                                                        e[fF]=p;
                                                                        l[fF]=0;
                                                                    else
                                                                    end;
                                                                end;
                                                            end;
                                                        end;
                                                        if t.multipoint and not WF and not t.magic and not HF and q<40 then
                                                            lF=I[UF];
                                                            for I=1,x(vF,UF,lF and t[lF]or 0),1 do
                                                                if q>=40 then
                                                                    break;
                                                                end;
                                                                local x=mF[I];
                                                                local cF,sF=YF(x,p,A,J,y,tF);
                                                                if cF then
                                                                    q+=1;
                                                                    local YF,VF=CF+I/1000,m(p,cF*tF,L,E);
                                                                    x=VF and VF.instance;
                                                                    if x and(x:IsDescendantOf(QF))then
                                                                        m7=true;
                                                                        local I=(VF.position-p).Magnitude;
                                                                        local eF,WF=G(gF,x.Name,I,0,M);
                                                                        if eF>=N(gF,I,M)then
                                                                            local D7=eF+JF+100000;
                                                                            if _F>b or _F==b and(D7>K or D7==K and YF<pF)then
                                                                                dF,wF=VF.position,VF.normal or w;
                                                                                b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,PF,rF,LF,ZF,XF,qF=_F,D7,YF,gF,QF,vF,UF,eF,WF,true,cF,x,VF.material,0,nil,nil,I,p;
                                                                            else
                                                                            end;
                                                                        else
                                                                        end;
                                                                    else
                                                                        if GF and x and(_F>b or not(K>jF[FF]))then
                                                                            fF+=1;
                                                                            c[fF]=gF;
                                                                            H[fF]=QF;
                                                                            _[fF]=vF;
                                                                            s[fF]=cF;
                                                                            F[fF]=sF;
                                                                            v[fF]=YF;
                                                                            u[fF]=jF[FF];
                                                                            V[fF]=true;
                                                                            e[fF]=p;
                                                                            l[fF]=0;
                                                                        else
                                                                        end;
                                                                    end;
                                                                else
                                                                end;
                                                            end;
                                                        else
                                                        end;
                                                        if j and not m7 and not HF and(_F>b or not(K>DF[FF]))then
                                                            local x,I=B(kF,p,uF,E,xF);
                                                            for B=1,I,1 do
                                                                lF=C[x+B];
                                                                local x=uF-lF;
                                                                local I=x.Magnitude;
                                                                if I>=0.5 then
                                                                    if I<=tF+5 then
                                                                        local YF=x/I;
                                                                        local x=m(lF,YF*(I+5),L,E);
                                                                        local m,L=x.instance,CF+0.5+B/100;
                                                                        if m and(m:IsDescendantOf(QF))then
                                                                            local kF=(x.position-lF).Magnitude;
                                                                            local cF,HF=G(gF,m.Name,kF,0,M);
                                                                            if cF>=N(gF,kF,M)then
                                                                                local sF=cF+JF+100000-B*0.01;
                                                                                if _F>b or _F==b and(sF>K or sF==K and L<pF)then
                                                                                    local uF,VF=true,x.position;
                                                                                    wF=x.normal or w;
                                                                                    local eF,CF,WF,m7=x.material,0;
                                                                                    b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,dF,PF,rF,LF,ZF,XF,qF=_F,sF,L,gF,QF,vF,UF,cF,HF,uF,YF,m,VF,eF,CF,WF,m7,kF,lF;
                                                                                else
                                                                                end;
                                                                            else
                                                                            end;
                                                                            break;
                                                                        elseif  GF and m and(_F>b or not(K>jF[FF]))then
                                                                            local m=fF+1;
                                                                            c[m]=gF;
                                                                            H[m]=QF;
                                                                            _[m]=vF;
                                                                            s[m]=YF;
                                                                            F[m]=I;
                                                                            v[m]=L;
                                                                            u[m]=jF[FF];
                                                                            V[m]=true;
                                                                            e[m]=lF;
                                                                            l[m]=B*0.01;
                                                                            fF=m;
                                                                        else
                                                                        end;
                                                                    else
                                                                    end;
                                                                else
                                                                end;
                                                            end;
                                                        else
                                                        end;
                                                    else
                                                    end;
                                                else
                                                end;
                                            else
                                            end;
                                        end;
                                    end;
                                    for m=1,fF,1 do
                                        zF=c[m];
                                        yF=OF and Y.picked[zF.UserId]and 1 or 0;
                                        local x,B=yF>=b and(yF>b or not(K>u[m]));
                                        if x then
                                            local I=V[m];
                                            B=if I then
                                                U<8
                                            else
                                                not I;
                                            else
                                                B=x;
                                            end;
                                            if B then
                                                U=if V[m]then
                                                    U+1
                                                else
                                                    U;
                                                    local B,I,L=H[m],s[m],e[m]or p;
                                                    local YF,kF,gF,QF=T(L,I,iF,E,B,F[m]);
                                                    x=YF and YF.instance;
                                                    if x then
                                                        local T=(YF.position-L).Magnitude;
                                                        local cF,HF=G(zF,x.Name,T,kF,M);
                                                        if cF>=(kF>0 and t.wall_min_damage or N(zF,T,M))then
                                                            local _F,sF=v[m],cF+JF-(l[m]or 0);
                                                            if yF>b or yF==b and(sF>K or sF==K and _F<pF)then
                                                                aF,dF,wF=_[m],YF.position,YF.normal or w;
                                                                b,K,pF,AF,MF,BF,NF,IF,RF,nF,EF,PF,rF,LF,ZF,XF,qF=yF,sF,_F,zF,B,UF,cF,HF,false,I,x,YF.material,kF,gF,QF,T,L;
                                                            else
                                                            end;
                                                        else
                                                        end;
                                                    else
                                                    end;
                                                else
                                                end;
                                            end;
                                            for m=1,fF,1 do
                                                c[m]=nil;
                                                H[m]=nil;
                                                _[m]=nil;
                                                s[m]=nil;
                                                F[m]=nil;
                                                v[m]=nil;
                                                u[m]=nil;
                                                V[m]=nil;
                                                e[m]=nil;
                                                l[m]=nil;
                                            end;
                                        end;
                                        if O.on and d~=0 and not aF then
                                            J,iF=#R,0;
                                            for m=1,a,1 do
                                                if iF>=12 then
                                                    break;
                                                end;
                                                y,GF=f[m],k[m];
                                                U=OF and Y.picked[y.UserId]and 1 or 0;
                                                if U>=b then
                                                    A=O.offset(GF,d);
                                                    if A.X~=0 or A.Y~=0 or A.Z~=0 then
                                                        j=g[m];
                                                        for m=1,J,1 do
                                                            if iF>=12 then
                                                                break;
                                                            end;
                                                            if U>b or not(K>KF[m])then
                                                                xF=R[m];
                                                                q=xF.group;
                                                                local m,Y=q==z and 1000000 or 0,xF.parts;
                                                                for T=1,#Y,1 do
                                                                    local x=Y[T];
                                                                    if hF[x]>-n then
                                                                        local Y=i.part(GF,x);
                                                                        if Y and(Y:IsA("BasePart"))then
                                                                            iF+=1;
                                                                            local B=Y.Position+A-p;
                                                                            local I=B.Magnitude;
                                                                            if I>0.5 and I<=tF+5 then
                                                                                local n=B/I;
                                                                                local B,L=O.hit(p,n,Y,A,I);
                                                                                local YF,UF,zF,JF,yF=B or I,0,0;
                                                                                local I,fF=LF,ZF;
                                                                                if t.magic then
                                                                                    LF,ZF=JF,yF;
                                                                                else
                                                                                    UF,zF,LF,ZF=O.path(p,n,YF,P,O.filter(E,GF));
                                                                                end;
                                                                                JF,B=G(y,x,YF,zF,M);
                                                                                yF=zF>0 and t.wall_min_damage or N(y,YF,M);
                                                                                if UF~=2 and JF>=yF then
                                                                                    local x,UF=JF+m,j*100+xF.slot+T;
                                                                                    if U>b or U==b and(x>K or x==K and UF<pF)then
                                                                                        b,K,pF,AF,MF,aF,BF,NF,IF,RF,nF,EF,dF,wF,PF,rF,XF,qF,TF=U,x,UF,y,GF,Y,q,JF,B,zF==0,n,Y,p+n*YF,L or-n,Y.Material,zF,YF,p,d;
                                                                                    else
                                                                                        LF,ZF=I,fF;
                                                                                    end;
                                                                                else
                                                                                    LF,ZF=I,fF;
                                                                                end;
                                                                            else
                                                                            end;
                                                                            break;
                                                                        end;
                                                                    end;
                                                                end;
                                                            else
                                                            end;
                                                        end;
                                                    else
                                                    end;
                                                else
                                                end;
                                            end;
                                        else
                                        end;
                                        if aF then
                                            if i.valid(AF,MF)then
                                                if not(aF:IsDescendantOf(MF))then
                                                    return nil;
                                                end;
                                            else
                                                return nil;
                                            end;
                                        else
                                            return nil;
                                        end;
                                        if O.on and d>0 and TF==0 and aF:IsA("BasePart")then
                                            U=O.offset(MF,d);
                                            if U.X~=0 or U.Y~=0 or U.Z~=0 then
                                                a=typeof(qF)=="Vector3"and qF or p;
                                                j=aF.Position+U-a;
                                                GF=j.Magnitude;
                                                if GF>0.5 and GF<=tF+5 then
                                                    q=j/GF;
                                                    R,z=O.hit(a,q,aF,U,GF);
                                                    y,J,iF,xF,A=R or GF,0,0;
                                                    local m,b=LF,ZF;
                                                    if t.magic then
                                                        LF,ZF=xF,A;
                                                    else
                                                        J,iF,LF,ZF=O.path(a,q,y,P,O.filter(E,MF));
                                                    end;
                                                    local K,i=G(AF,aF.Name,y,iF,M);
                                                    OF=iF>0 and t.wall_min_damage or N(AF,y,M);
                                                    if J~=2 and K>=OF then
                                                        TF,NF,IF,RF,nF,EF,dF,wF,PF,rF,XF,qF=d,K,i,iF==0,q,aF,a+q*y,z or-q,aF.Material,iF,y,a;
                                                    else
                                                        LF,ZF=m,b;
                                                    end;
                                                else
                                                end;
                                            else
                                            end;
                                        else
                                        end;
                                        d=nil;
                                        if LF then
                                            d={};
                                            j=0;
                                            for m=1,ZF-1,1 do
                                                J=LF[m];
                                                if J then
                                                    if J.instance then
                                                        A=j+1;
                                                        d[A]={Position=J.position,Instance=J.instance,Material=J.material and J.material.Name or"Plastic",Normal=J.normal or w,Exit=m%2==0};
                                                        j=A;
                                                    else
                                                    end;
                                                else
                                                end;
                                            end;
                                        else
                                            d=r;
                                        end;
                                        return{player=AF,char=MF,part=aF,shot={visible=RF,dir=nF,hit_part=EF,hit_pos=dF,normal=wF,material=PF,walls=rF,wall_hits=d,dist=XF,origin=qF},dmg=NF,armor_dmg=IF or 0,group=BF,lead=TF};
                                    end
                                };
                                h.teardown(function()o(f,0);
                                o(k,0);
                                o(g,0);
                                o(Q,0);
                                o(c,0);
                                o(H,0);
                                o(_,0);
                                o(s,0);
                                o(F,0);
                                o(v,0);
                                o(u,0);
                                o(V,0);
                                o(e,0);
                                o(l,0);
                                o(C,0);
                                table.clear(W);
                                o(mF,0);
                                o(Z,0);
                                table.clear(DF);
                                table.clear(jF);
                                table.clear(hF);
                                table.clear(bF);
                                table.clear(KF);
                                table.clear(SF);
                                table.clear(oF);
                                X=nil;
                            end);
                            return S;
                        end;
                        D.ao=function()local m=D.load("q").white;
                        return{on=false,team_check=true,auto_wall=false,boxes={head=true,chest=true,stomach=true,arms=true},prefer="head",min_damage=0,wall_min_damage=0,auto_revolver=false,auto_switch=false,hit_chance=70,draw_fov=false,fov_col=m,fov_grad=false,fov_col2=m,fov_fill=false,fov_fill_col=m,fov_fill_grad=false,fov_fill_col2=m};
                    end;
                    D.ap=function()local m,j=D.load("b"),D.load("a");
                    local h=D.load("h");
                    local b,K=D.load("j"),D.load("Z");
                    local S=D.load("ag");
                    local o=D.load("ao");
                    local t=D.load("al");
                    local G=D.load("aj");
                    local i=m.lp;
                    local Y=m.workspace;
                    local O=m.input;
                    local T,x=m.storage,m.clips;
                    local p=m.keyframes;
                    local A,M,a,B=m.getups,m.info,b.weapon,Enum.UserInputType.MouseButton2;
                    local N=math.max;
                    local I=math.min;
                    local R=math.clamp;
                    local n=math.huge;
                    local E=os.clock;
                    local d,w=m.plain,{};
                    local P=m.weak();
                    local r=m.weak();
                    local L,Z,X=m.weak(),0,0.03333333333333333;
                    local q=-n;
                    local U,z,J=-n,false;
                    m=type(a)=="table"and rawget(a,"startRevolverCharge")or nil;
                    if type(m)=="function"and type(A)=="function"and type(M)=="function"then a,b=pcall(A,m);
                    if a and type(b)=="table"then for y,y in b,nil,nil do
                        if type(y)=="function"and M(y,"n")=="completeRevolverChargeShot"then J=y;
                        break;
                    end;
                end;
            else
            end;
        else
        end;
        local function y(f)if type(f)~="table"then return nil;
    elseif  f.ShootingOptions~="Revolver"then return nil;
end;
local k=f.FireModes;
f=type(k)=="table"and k.Primary or nil;
if type(f)=="table"then if f.InputBehavior=="Charge"then return f;
end;
end;
return nil;
end;
local function f(k,g)local Q=k.Viewmodel;
k=type(Q)=="table"and Q.Animation or nil;
if type(k)~="table"then return nil;
end;
Q=g.Animation;
return type(Q)=="string"and k:getAnimation(Q)or nil or(k:getAnimation("Shoot"));
end;
local function k(g)local Q;
if g:IsA("KeyframeSequence")then
    local c=g:GetKeyframes();
    for H=1,#c,1 do
        local _=c[H];
        H=_:GetMarkers();
        for c=1,#H,1 do
            Q=if H[c].Name=="Shoot"then if Q then
                if _.Time<Q then
                    _.Time
                else
                    Q
                else
                    _.Time
                else
                    Q;
                end;
            end;
        else
            local c=g:GetDescendants();
            for g=1,#c,1 do
                local H=c[g];
                if H:IsA("MarkerCurve")then
                    g=H:GetMarkers();
                    for c=1,#g,1 do
                        local H=g[c];
                        Q=if H.Value=="Shoot"then if Q then
                            if H.Time<Q then
                                H.Time
                            else
                                Q
                            else
                                H.Time
                            else
                                Q;
                            end;
                        else
                        end;
                    end;
                end;
                return Q;
            end;
            local function g(Q,c,H)if not(Q)then
                return nil;
            end;
            local _,s=pcall(Q[c],Q,H);
            if _ then
                if typeof(s)~="Instance"then return nil;
            end;
        else
            return nil;
        end;
        _,Q=pcall(k,s);
        pcall(s.Destroy,s);
        if _ then
            if type(Q)=="number"then return Q;
        end;
    end;
    return nil;
end;
local function k(Q)local c=g(x,"GetAnimationClipAsync",Q)or g(p,"GetKeyframeSequenceAsync",Q);
if c then
    if j.alive()then
        w[Q]=c;
    end;
end;
end;
local function x(p)if type(p)=="string"then if p~=""then if w[p]==nil then
    w[p]=false;
    j.spawn(k,p);
end;
end;
end;
end;
A=T:FindFirstChild("Database");
b=A and(A:FindFirstChild("Custom"));
T=b and(b:FindFirstChild("Weapons"));
if T then
    b=T:GetChildren();
    for T=1,#b,1 do
        a=b[T];
        if a:IsA("ModuleScript")then
            A,M=pcall(require,a);
            T=A and y(M)or nil;
            m=T and M.CameraAnimations;
            if typeof(m)=="Instance"then local b=m:FindFirstChild(type(T.Animation)=="string"and T.Animation or"Shoot");
            if b then
                if b:IsA("Animation")then
                    x(b.AnimationId);
                end;
            end;
        end;
    end;
end;
end;
local function m(b,T)local p,A=N(tonumber(b.ChargeTime)or 0,0),T and T.Animation;
b=A and A.AnimationId;
x(b);
A=b and w[b];
if A then
    return N(p,A)+0.03333333333333333,A;
end;
return p+0.05,nil;
end;
local function b(T,x)P[T]=nil;
r[T]=nil;
L[T]=x;
if T.IsChargeFiring then
    d(T.cancelRevolverCharge,T,false);
end;
end;
local function T(x,p)if x.IsDestroyed then
    return false;
elseif  not(x.IsEquipped)then
    return false;
end;
if x.IsShooting then
    return false;
elseif  x.IsReloading then
    return false;
elseif  x.IsAdjustingSuppressor then
    return false;
elseif  x.IsAlternativeFireHeld then
    return false;
elseif  x.IsInspecting then
    return false;
end;
local A=x.Rounds;
if type(A)~="number"then return false;
elseif  A<=0 then
    return false;
end;
if p-(L[x]or-n)<0.05 then
    return false;
end;
if O:IsMouseButtonPressed(B)then
    return false;
elseif  Y:GetAttribute("GameState")=="Buy Period"then return false;
end;
if i:GetAttribute("IsDefusingBomb")==true then
    return false;
elseif  i:GetAttribute("IsLocallyDefusingBomb")==true then
    return false;
end;
if not(G.alive(i.Character))then
    return false;
end;
A=x.Viewmodel;
p=type(A)=="table"and A.Animation or nil;
A=type(p)=="table"and p:getAnimation("Equip")or nil;
p=A and A.Length or 0;
return(p>0 and p*0.925 or 0.5)<tick()-(tonumber(x.WeaponEquippedTick)or 0);
end;
local function Y(O)local x=O and P[O];
if x==nil then
    return nil,nil;
elseif  O.IsChargeFiring~=true then
    return nil,nil;
elseif  r[O]~=O.ChargeStartTick then
    return nil,nil;
end;
return x,tick()-(tonumber(O.ChargeStartTick)or 0);
end;
local function O(x)local p,A=Y(x);
return p~=nil and p-A<=0.05;
end;
local function x(p)if p-U<0.1 then
    local A=z;
    return A;
end;
U,z=p,false;
p=i.Character;
local A=p and(p:FindFirstChild("HumanoidRootPart"));
if not(A)then
    return false;
end;
local M,a,B=A.Position,h.all();
for h=1,B,1 do
    p=a[h];
    if p~=i then
        h=p.Character;
        if h then
            local i,A=G.valid(p,h);
            if i then
                if A then
                    if(A.Position-M).Magnitude<=50 then
                        z=true;
                        break;
                    end;
                end;
            end;
        end;
    end;
end;
B=z;
return B;
end;
local function h(G)local i=G-q<0.75 or x(G);
return i;
end;
local G={spot=function(i)q=i or E();
end,engage=function(i,x)x=x or(E());
q=x;
local p,A=Y(i);
if p then
    if p-A>0.05 then
        if not(K.held())then
            b(i,x);
        end;
    end;
end;
end,wait=function(i)local x,p=Y(i);
if not(x)then
    return nil,nil;
end;
return N(x-p,0),x;
end,ready=function(i)local x,p=Y(i);
i=x~=nil and p>=x and p<=x+X;
return i;
end,held=function(i)return Y(i)~=nil;
end,can_slam=function(i,Y)if i then
    if i.IsChargeFiring then
        return false;
    end;
else
    return false;
end;
return(Y or E())-(L[i]or-n)>=0.05;
end
};
G.fire=function(i)local Y=y(i.Properties);
if Y then
    if not(G.ready(i))then
        return false;
    end;
else
    return false;
end;
local x=f(i,Y);
Y=nil;
if J then
    Y=d(J,i);
else
    i.CurrentWalkSpeedOverride=nil;
    Y=d(i.shoot,i,"Primary");
end;
if not(i.IsChargeFiring)then
    P[i]=nil;
    r[i]=nil;
    if x then
        if x.Speed==0 then
            pcall(x.AdjustSpeed,x,1);
        end;
    end;
end;
return Y;
end;
G.slam=function(i)if not(G.can_slam(i,E()))then
    return false;
end;
return d(i.shoot,i,"Secondary");
end;
G.pull=function(i,Y)if G.ready(i)then
    return G.fire(i);
end;
if Y then
    return G.slam(i);
end;
return false;
end;
local function i(Y,x,p,A)local M=Y.ChargeShootConnection;
if M then
    pcall(M.Disconnect,M);
    Y.ChargeShootConnection=nil;
end;
M=Y.ChargeThread;
if M then
    pcall(task.cancel,M);
    Y.ChargeThread=nil;
end;
M=f(Y,x);
local a,B=m(x,M);
x=tick()-(tonumber(Y.ChargeStartTick)or 0);
P[Y]=a;
if M then
    local m,U=N((B or a)-0.01,0),M.TimePosition;
    if M.Speed~=0 then
        if U+p>=m then
            M:AdjustSpeed(0);
        end;
    end;
    if M.Speed==0 then
        local p=I(x,m);
        if U<p then
            M.TimePosition=p;
        elseif  U>m then
            M.TimePosition=p;
        end;
    end;
end;
if x<a then
    return;
end;
if K.held()then
    if G.fire(Y)then
        return;
    end;
end;
if Y.IsChargeFiring then
    if x>a+X then
        b(Y,A);
    end;
end;
end;
G.step=function()local m=E();
local Y=R((m-Z)*2,0.02,0.1);
Z=m;
X=R(Y,0.03333333333333333,0.05);
local x=t.ensure();
local t=x and y(x.Properties);
if not(t)then
    return;
end;
if x.IsChargeFiring then
    L[x]=m;
end;
local p,A=S.on and S.auto_revolver,o.on and o.auto_revolver;
local M=p or A;
M=if M and(if p then
    S.auto_switch
else
    not p)and(if A then
        o.auto_switch
    else
        not A)then
            if h(m)then
                false
            else
                M
            else
                M;
                if P[x]~=nil then
                    if x.IsChargeFiring~=true then
                        P[x]=nil;
                        r[x]=nil;
                    elseif  r[x]~=x.ChargeStartTick then
                        P[x]=nil;
                        r[x]=nil;
                    elseif  M then
                        i(x,t,Y,m);
                        return;
                    elseif  K.held()then
                        i(x,t,Y,m);
                        return;
                    elseif  O(x)then
                        i(x,t,Y,m);
                        return;
                    else
                        b(x,m);
                        return;
                    end;
                end;
                if M then
                    if not(x.IsChargeFiring)then
                        if T(x,m)then
                            if d(x.startRevolverCharge,x,nil)then
                                if x.IsChargeFiring then
                                    x.IsFireHeld=false;
                                    x.FireInputBinding=nil;
                                    r[x]=x.ChargeStartTick;
                                    L[x]=m;
                                    i(x,t,Y,m);
                                end;
                            end;
                        end;
                    end;
                end;
            end;
            j.teardown(function()for m in P,nil,nil do
                P[m]=nil;
                if m.IsChargeFiring then
                    if not(m.IsDestroyed)then
                        d(m.cancelRevolverCharge,m,false);
                    end;
                end;
            end;
            table.clear(r);
            table.clear(L);
            table.clear(w);
            q,z=-n,false;
        end);
        return G;
    end;
    D.aq=function()local m,j,h,b=D.load("b"),D.load("a"),D.load("j"),D.load("Z");
    local K=D.load("V");
    local S=D.load("M");
    local o=D.load("Y");
    local t=D.load("ag");
    local G=D.load("ah");
    local i=D.load("aj");
    local Y=D.load("al");
    local O=D.load("an");
    local T=D.load("ap");
    local x=D.load("g");
    local p=m.lp;
    local A=m.workspace;
    local M,a=m.info,m.plain;
    local B,N,I,R,n=h.weapon,h.bullet,h.camera,h.crosshair,h.remotes;
    local E=h.hints;
    local d=h.root_frame;
    local w,P=h.hit_flinch,h.fire_ready;
    local r=h.legit_ready;
    local L=table.pack;
    local Z=table.unpack;
    local X=math.max;
    local q=math.abs;
    local U,U,z,J=math.floor,L(),{tick=nil,seq=nil,id=nil};
    local y,f=h.mv_runtime,h.local_char;
    h=type(f)=="table"and rawget(f,"GetRemoteViewTick")or nil;
    if type(y)=="table"and type(h)=="function"and type(m.getups)=="function"then local k,g=pcall(m.getups,h);
    if k and type(g)=="table"then for k,k in g,nil,nil do
        if type(k)=="table"and getmetatable(k)==y then
            J=k;
            break;
        end;
    end;
else
end;
else
end;
local function k()local g=J and rawget(J,"_remoteClock");
if type(g)~="table"then return true;
end;
local Q,c,H=rawget(g,"_position"),rawget(g,"_latestTicks"),rawget(g,"_renderOffsetTicks");
if type(Q)~="number"then return true;
elseif  type(c)~="number"then return true;
elseif  type(H)~="number"then return true;
end;
return Q-H-c<=1;
end;
local function g(Q)local c=Q.VisualRoot;
if typeof(c)=="Vector3"then return c;
end;
c=Q.Actor;
if type(d)=="table"then local Q,H=pcall(d.simulationToVisualRootPosition,c.Position,c.DuckAmount);
if Q then
    if typeof(H)=="Vector3"then return H;
end;
end;
end;
return c.Position;
end;
local function d(Q,c)local H=#Q;
local _=Q[H];
local s,F=_.Actor.Generation,_.Actor.ActorId;
if c>=_.ServerTick then
    return g(_),_.Actor.LookYaw;
end;
for v=H-1,1,-1 do
    _=Q[v];
    if _.ServerTick<=c then
        local H=Q[v+1];
        if _.Actor.Generation~=s then
            return nil,nil;
        elseif  _.Actor.ActorId~=F then
            return nil,nil;
        elseif  H.Actor.Generation~=s then
            return nil,nil;
        elseif  H.Actor.ActorId~=F then
            return nil,nil;
        end;
        local Q=H.ServerTick-_.ServerTick;
        local s,F,v=Q>0 and(c-_.ServerTick)/Q or 0,_.Actor.LookYaw,H.Actor.LookYaw;
        return g(_):Lerp(g(H),s),F+((v-F+3.141592653589793)%6.283185307179586-3.141592653589793)*s;
    end;
end;
return nil,nil;
end;
local function g(Q)local c,H=J and rawget(J,"_remoteClock"),J and rawget(J,"_remoteBuffer");
if type(c)~="table"then return nil;
elseif  type(H)~="table"then return nil;
end;
local _,s=Q.player;
if x.is(_)then
    local x,F=_:GetAttribute("ActorId"),rawget(H,"_actorIdToKey");
    s=x~=nil and type(F)=="table"and F[x]or nil;
else
    s=if _ then
        _.UserId
    else
        s;
    end;
    _=rawget(H,"_actors");
    local x=s~=nil and type(_)=="table"and _[s]or nil;
    _=type(x)=="table"and x.Samples or nil;
    if type(_)~="table"then return nil;
elseif #_==0 then
    return nil;
end;
local s,F=pcall(J.getRemoteViewTick,J);
local J,v,u=rawget(H,"_latestServerTick"),rawget(c,"_latestAtSeconds"),rawget(c,"_hz");
if s then
    if type(F)~="number"then return nil;
elseif  type(J)~="number"then return nil;
elseif  type(v)~="number"then return nil;
elseif  type(u)~="number"then return nil;
end;
else
    return nil;
end;
c=_[#_];
s,H=c.ServerTick,x.Activity;
x=type(H)=="table"and H[#H]or nil;
s=if type(x)=="table"then if x.Active then
    if x.Generation==c.Actor.Generation then
        if x.ActorId==c.Actor.ActorId then
            if type(x.ServerTick)=="number"then if x.ServerTick>s then
                x.ServerTick
            else
                s
            else
                s
            else
                s
            else
                s
            else
                s
            else
                s;
                x=X(F,J+(p:GetNetworkPing()+X(os.clock()-v,0))*u-11);
                x=if x>s then
                    s
                else
                    x;
                    if q(x-F)<0.25 then
                        return nil;
                    end;
                    F,v,c=Q.char and i.part(Q.char,"HumanoidRootPart"),d(_,x);
                    if F then
                        if v then
                            if type(c)~="number"then return nil;
                        end;
                    else
                        return nil;
                    end;
                else
                    return nil;
                end;
                return x,CFrame.new(v)*CFrame.Angles(0,c,0)*F.CFrame:Inverse();
            end;
            local function x(d,J,Q)z.tick=nil;
            if d.rewound then
                return;
            elseif  J then
                if type(Q)~="number"then return;
            end;
        else
            return;
        end;
        d.rewound=true;
        local c=d.shot;
        if type(c)~="table"then return;
    elseif  typeof(c.origin)~="Vector3"then return;
elseif  typeof(c.hit_pos)~="Vector3"then return;
end;
local H,_=g(d);
if not(H)then
    return;
end;
d=_*c.hit_pos;
local g=d-c.origin;
local s=g.Magnitude;
if s<=0.001 then
    return;
end;
c.hit_pos=d;
c.dir=g/s;
c.dist=s;
if typeof(c.normal)=="Vector3"then c.normal=_:VectorToWorldSpace(c.normal);
end;
z.tick=H;
z.seq=Q;
z.id=J.Identifier;
end;
h=type(n)=="table"and n.Inventory or nil;
y=type(h)=="table"and h.ShootWeapon or nil;
if type(y)=="table"then if type(rawget(y,"Send"))=="function"then j.field(y,"Send",function(d)return function(J,...)o.mark();
local g=z.tick;
if g then
    z.tick=nil;
    if type(J)=="table"then if J.Seq==z.seq+1 then
        if J.Identifier==z.id then
            J.ViewTick=g;
        end;
    end;
end;
end;
return d(J,...);
end;
end);
end;
end;
if type(w)=="table"then h={"flickHead","flinchBody"};
for d,d in h,nil,nil do
    if type(rawget(w,d))=="function"then j.field(w,d,function(h)return function(...)if t.on then
        return;
    end;
    return h(...);
end;
end);
end;
end;
end;
local h={};
if type(I)=="table"then local d;
d=j.detour(rawget(I,"setWeaponRecoil"),function(...)if t.no_recoil then
    return nil;
end;
return d(...);
end);
local d;
d=j.detour(rawget(I,"weaponKick"),function(...)if t.no_recoil then
    return nil;
end;
return d(...);
end);
end;
if type(N)=="table"then local d;
d=j.detour(rawget(N,"getTrueSpread"),function(...)if t.no_spread then
    return 0;
end;
return d(...);
end);
end;
y=type(R)=="table"and rawget(R,"UpdateCrosshair")or nil;
if type(y)=="function"and type(m.getups)=="function"and type(M)=="function"then I,f=pcall(m.getups,y);
if I and type(f)=="table"then local m=UDim2.new();
for I,R in f,nil,nil do
    if type(R)=="function"then if M(R,"n")=="calculateRecoilOffset"then j.upvalue(y,I,function(...)if t.no_recoil then
        return m;
    end;
    return R(...);
end);
break;
end;
end;
end;
end;
end;
local function m(M,I)if b.manual[M]~=I then
    return;
end;
I.thread=nil;
local R=b.alive;
if(if R then
    I.generation~=b.generation
else
    not R)or not t.rapid or Y.held()~=M or not b.held()or not b.can_force(M,"rapid")then
        b.manual[M]=nil;
        b.last_target[M]=nil;
        return;
    end;
    R=o.wait(M);
    if R>0 then
        I.thread=task.delay(R+0.001,m,M,I);
        return;
    end;
    R=b.force(M,I.args,"rapid");
    if b.manual[M]~=I then
        return;
    elseif  I.generation~=b.generation then
        return;
    end;
    if not R then
        b.manual[M]=nil;
        b.last_target[M]=nil;
        return;
    end;
    b.last_shot=os.clock();
    I.thread=task.defer(m,M,I);
end;
local function M(I,R)if b.manual[I]then
    return;
elseif  b.alive then
    if not(t.rapid)then
        return;
    end;
else
    return;
end;
b.cancel();
if b.alive then
    if t.rapid then
        if Y.held()~=I then
            return;
        elseif  b.held()then
            if not(b.can_force(I,"rapid"))then
                return;
            end;
        else
            return;
        end;
    else
        return;
    end;
else
    return;
end;
local d={args=R,generation=b.generation,thread=nil};
b.manual[I]=d;
b.open_gate(I);
d.thread=task.defer(m,I,d);
end;
local function m(I,R)local d,w=I and I.Properties,A.CurrentCamera;
if d then
    if d.Class~="Weapon"then return nil;
elseif  w then
else
    return nil;
end;
else
    return nil;
end;
I=S.origin(w);
w=O.find(d,I,true,R);
if not w then
    return nil;
end;
return d,I,w;
end;
local function I(R,d,w,J)if b.alive then
    if not(t.double_tap)then
        return;
    end;
else
    return;
end;
if type(R.Rounds)~="number"then return;
elseif  R.Rounds<=0 then
    return;
end;
if b.manual[R]then
    return;
elseif  b.has_pending(R)then
    return;
end;
local y,f=b.generation;
f=task.defer(function()local g=b.alive;
if(if g then
    y~=b.generation
else
    not g)or not t.double_tap then
        b.pending[f]=nil;
        return;
    elseif  Y.held()~=R then
        b.pending[f]=nil;
        return;
    elseif  b.manual[R]then
        b.pending[f]=nil;
        return;
    end;
    g=o.wait(R);
    if g>0 then
        task.wait((getgenv()._bs_dt_fast and math.min(g,0.03) or g)+0.001);
        local Q=b.alive;
        if(if Q then
            y~=b.generation
        else
            not Q)or not t.double_tap then
                b.pending[f]=nil;
                return;
            elseif  Y.held()~=R then
                b.pending[f]=nil;
                return;
            elseif  b.manual[R]then
                b.pending[f]=nil;
                return;
            end;
        end;
        g=false;
        if w or J then
            local y,Q,c;
            if J then
                y,Q,c=m(R,J);
            else
            end;
            if c then
            else
                y,Q,c=m(R);
            end;
            if c then
                b.bind(y,Q,c);
                g=true;
            else
                if w then
                    b.pending[f]=nil;
                    return;
                end;
            end;
        else
        end;
        if b.manual[R]then
            if g then
                b.unbind();
            end;
            b.pending[f]=nil;
            return;
        end;
        local w=b.force(R,d,"double");
        if g then
            b.unbind();
        end;
        b.pending[f]=nil;
        if w then
            b.last_shot=os.clock();
        end;
    end);
    b.pending[f]=R;
end;
Y.on_apply=function(R,d)if R and not t.double_tap then
    b.cancel();
elseif  d~=t.rapid then
    b.cancel();
end;
if d~=t.rapid then
    b.last_scan=0;
end;
if not(t.on)then
    G.clear();
end;
end;
if P then
    j.field(B,"shoot",function(R)return function(d,...)if b.alive then
        if b.forcing[d]then
            return R(d,...);
        end;
    else
        return R(d,...);
    end;
    if b.manual[d]then
        b.open_gate(d);
        b.last_target[d]=nil;
        return nil;
    end;
    local w=b.intent[d]==true;
    local J,y=t.rapid and not w and b.held(),L(...);
    b.last_target[d]=nil;
    local f,g,Q,c=tonumber(d.ShotSeq),tonumber(d.Rounds),L(R(d,...)),b.last_target[d];
    b.last_target[d]=nil;
    local R,H=tonumber(d.ShotSeq),tonumber(d.Rounds);
    local _=f and R and R>f;
    if _ or(if g then
        if H then
            H<g
        else
            _
        else
            _)then
                o.mark(d);
                if J then
                    M(d,y);
                else
                    I(d,y,w,c);
                end;
            end;
            return Z(Q,1,Q.n);
        end;
    end);
end;
local function M(I)local R=n and n.Inventory;
local n=R and R.ReloadWeapon;
if type(n)~="table"then return false;
elseif  type(n.Send)~="function"then return false;
end;
if I then
    if I.IsDestroyed then
        return false;
    elseif  I.IsEquipped~=true then
        return false;
    elseif  I.IsAdjustingSuppressor then
        return false;
    end;
else
    return false;
end;
local d=I.Properties;
if type(d)~="table"then return false;
elseif  d.Class~="Weapon"then return false;
elseif  d.RechargeTime then
    return false;
end;
local w,J,y=tonumber(d.Rounds),tonumber(I.Rounds),tonumber(I.Capacity);
if w then
    if J then
        if y then
            if J>=w then
                return false;
            end;
        else
            return false;
        end;
    else
        return false;
    end;
else
    return false;
end;
local f=I.Identifier;
if type(f)~="string"then return false;
end;
local g=A:GetAttribute("Gamemode")=="Deathmatch";
if y<=0 then
    if not(g)then
        return false;
    end;
end;
if I.IsChargeFiring then
    a(I.cancelRevolverCharge,I,false,false);
end;
local Q=R.CreateMagazine;
if type(Q)=="table"then if type(Q.Send)=="function"then pcall(Q.Send,f);
end;
end;
if not(pcall(n.Send,{Identifier=f,Rounds=J,Capacity=y}))then
    return false;
end;
if g and tonumber(d.ReloadAnimationCount)==1 then
    I.Rounds=w;
    I.Capacity=tonumber(d.Capacity)or y;
else
    Q=q(w-J);
    if y-Q>0 then
        I.Rounds=w;
        I.Capacity=X(0,y-Q);
    else
        I.Rounds=J+y;
        I.Capacity=0;
    end;
end;
I.CurrentReloadIdentity=nil;
I.IsReloading=false;
I.IsShooting=false;
I.CurrentWalkSpeedOverride=nil;
y=rawget(I,"ReloadTrackFinishedConnection");
if y then
    pcall(y.Disconnect,y);
    I.ReloadTrackFinishedConnection=nil;
end;
b.open_gate(I);
a(I.stopAllAnimations,I);
if E then
    if type(E.clearHint)=="function"then a(E.clearHint,E,"Reload");
end;
end;
return true;
end;
if P and type(B.reload)=="function"then j.field(B,"reload",function(B)return function(I,...)if t.insta_reload then
    if b.alive then
        local R,n=pcall(M,I);
        if R then
            if n then
                return;
            end;
        end;
    end;
end;
return B(I,...);
end;
end);
end;
local M={weapon=nil,seq=nil,at=0,target=false};
local function B(I)local R,n,E=I.char,I.part,I.shot;
I=type(E)=="table"and E.hit_part or nil;
return R~=nil and R.Parent~=nil and R:GetAttribute("Dead")==false and typeof(n)=="Instance"and n:IsDescendantOf(R)and typeof(I)=="Instance"and I:IsDescendantOf(R);
end;
local function I(R,n)local E=b.target;
if E then
    if b.props==R then
        if b.origin==n then
            if B(E)then
                if i.valid(E.player,E.char)then
                    return E;
                end;
            end;
        end;
    end;
end;
E=O.find(R,n,t.magic==true);
if E then
    if B(E)then
        return E;
    end;
end;
return nil;
end;
local function i(R,n,E)local d=A.CurrentCamera;
if not(d)then
    return R(n,E);
end;
local w,X=S.origin(d);
if not(X)then
    return R(n,E);
end;
X=d.CFrame;
d.CFrame=X.Rotation+w;
w=L(pcall(R,n,E));
d.CFrame=X;
if not(w[1])then
    error(w[2],0);
end;
return Z(w,2,w.n);
end;
if r then
    j.field(N,"_performRaycast",function(R)return function(n,E)if K.weapon then
        if n then
            if n.Weapon==K.weapon then
                if K.cframe then
                    local d=A.CurrentCamera;
                    if not(d)then
                        return R(n,0);
                    end;
                    local w=d.CFrame;
                    d.CFrame=K.cframe;
                    local K=L(pcall(R,n,0));
                    d.CFrame=w;
                    if not(K[1])then
                        error(K[2],0);
                    end;
                    return Z(K,2,K.n);
                end;
            end;
        end;
    end;
    local K=n and n.Properties;
    if t.on then
        if not(K)then
            return i(R,n,E);
        end;
    else
        return i(R,n,E);
    end;
    local d=A.CurrentCamera;
    if not(d)then
        return R(n,E);
    end;
    local w=n.Weapon;
    local L,Z=w and tonumber(w.ShotSeq),os.clock();
    local X;
    if w and M.weapon==w and M.seq==L and Z-M.at<0.02 then
        X=M.target;
        X=X and(if B(X)then
            X
        else
            false);
        else
            X=I(K,(S.origin(d)))or false;
            M.weapon=w;
            M.seq=L;
            M.at=Z;
            if X then
                x(X,w,L);
            end;
        end;
        M.target=X;
        if not(X)then
            return i(R,n,E);
        end;
        L=X.shot;
        K=L.hit_part;
        Z=K:IsA("BasePart");
        if(if Z then
            typeof(L.hit_pos)~="Vector3"else not Z)or typeof(L.dir)~="Vector3"or L.dir.Magnitude<=1.0E-4 or typeof(L.normal)~="Vector3"or type(L.dist)~="number"or L.dist~=L.dist or L.dist<=0 or type(L.wall_hits)~="table"then M.target=false;
            z.tick=nil;
            return i(R,n,E);
        end;
        Z=typeof(L.origin)=="Vector3"and L.origin or S.origin(d);
        d=L.hit_pos-Z;
        local x=d.Magnitude;
        if x<=1.0E-4 or q(x-L.dist)>0.05 or d.Unit:Dot(L.dir.Unit)<0.999 then
            M.target=false;
            z.tick=nil;
            return i(R,n,E);
        end;
        E,n,x={},L.wall_hits,0;
        for i=1,#n,1 do
            x+=1;
            E[x]=n[i];
        end;
        n=if typeof(L.material)=="EnumItem"then L.material.Name
    else
        if typeof(K.Material)=="EnumItem"then K.Material.Name else"Plastic";
        E[x+1]={Position=L.hit_pos,Instance=K,Material=n,Normal=L.normal,Exit=false};
        if w then
            b.last_target[w]=X.char;
        end;
        G.reserve(X);
        return{Distance=L.dist,Origin=Z,Direction=L.dir,Hits=E};
    end;
end);
j.field(N,"setActive",function(j)return function(K,G)if G then
    b.cancel();
    Y.adopt(K.Weapon);
    b.intent[K.Weapon]=nil;
    Y.activate(K.Weapon);
elseif  K.Weapon==Y.weapon then
    b.intent[K.Weapon]=nil;
    b.cancel();
    Y.adopt(nil);
    Y.activate(nil);
end;
return j(K,G);
end;
end);
end;
local function j(K)if A:GetAttribute("GameState")=="Buy Period"then return false;
end;
if p:GetAttribute("IsDefusingBomb")==true then
    return false;
elseif  p:GetAttribute("IsLocallyDefusingBomb")==true then
    return false;
end;
local G=K.Viewmodel;
local i=type(G)=="table"and G.Animation or nil;
if type(i)~="table"then return true;
elseif  type(i.getAnimation)~="function"then return true;
end;
local G,x=pcall(i.getAnimation,i,"Equip");
i=G and x and tonumber(x.Length)or 0;
return tick()-(tonumber(K.WeaponEquippedTick)or 0)>i*0.925;
end;
h.auto=function()if r then
    if t.on then
        if not(t.auto_shoot)then
            return;
        end;
    else
        return;
    end;
else
    return;
end;
if b.held()then
    return;
elseif  not(k())then
    return;
end;
local K,G=os.clock(),Y.held();
if G then
    if b.manual[G]then
        return;
    end;
else
    return;
end;
local i=G.Properties;
if i then
    if i.Class~="Weapon"then return;
end;
else
    return;
end;
if P then
    if t.rapid then
        if b.can_force(G,"rapid")then
            if o.wait(G,i,K)>0 then
                return;
            end;
            if K-b.last_scan<0.033 then
                return;
            end;
            b.last_scan=K;
            local Y,x,p=m(G);
            if not(p)then
                return;
            end;
            b.bind(Y,x,p);
            p=b.force(G,U,"rapid");
            b.unbind();
            if p then
                b.last_shot=K;
            end;
            return;
        end;
    end;
end;
if G.IsAdjustingSuppressor then
    return;
elseif  G.IsReloading then
    if i.MuzzleType~="ShotGun"then return;
end;
end;
if G.Rounds then
    if G.Rounds<=0 then
        return;
    end;
else
    return;
end;
local m,Y=i.ShootingOptions=="Revolver",t.auto_revolver;
local x,p=if Y then
    t.auto_switch
else
    not Y,false;
    if m then
        if G.IsShooting then
            return;
        end;
        if T.ready(G)then
        else
            if x and T.can_slam(G,K)then
            else
                if x then
                    if not(T.held(G))then
                        return;
                    end;
                else
                    return;
                end;
                p=true;
            end;
        end;
    else
    end;
    if o.wait(G,i,K)>0 then
        return;
    elseif  not(j(G))then
        return;
    end;
    Y=A.CurrentCamera;
    if not Y then
        return;
    end;
    local j=S.origin(Y);
    Y=O.find(i,j,true);
    if not Y then
        return;
    end;
    if t.auto_scope then
        if i.HasScope then
            if not(G.IsAiming)then
                if type(G.scope)=="function"then b.open_gate(G);
                a(G.scope,G,true);
                if G.IsAiming then
                    return;
                end;
            end;
        end;
    end;
end;
if m then
    if p then
        T.engage(G,K);
        return;
    end;
    T.spot(K);
end;
b.bind(i,j,Y);
b.open_gate(G);
Y,j=tonumber(G.ShotSeq),tonumber(G.Rounds);
b.intent[G]=true;
i=if m then
    T.pull(G,x)
else
    a(G.shoot,G);
    b.intent[G]=nil;
    b.unbind();
    x,m=tonumber(G.ShotSeq),tonumber(G.Rounds);
    G=Y and x and x>Y;
    G=G or(if j then
        if m then
            m<j
        else
            G
        else
            G);
            if i then
                if G then
                    b.last_shot=K;
                end;
            end;
        end;
        return h;
    end;
    D.ar=function()local m=D.load("b");
    local j=D.load("a");
    local h=Color3.new(1,1,1);
    local b,K=math.floor,{};
    K.__index=K;
    K.new=function(S)return setmetatable({order=S or 999},K);
end;
K.build=function(S)local o=S.gui;
if o then
    if o.Parent then
        return true;
    end;
end;
o=m.screen(S.order);
if not(o)then
    return false;
end;
j.own(o);
local m=Instance.new("Frame");
m.BackgroundColor3=h;
m.BackgroundTransparency=1;
m.BorderSizePixel=0;
m.AnchorPoint=Vector2.new(0.5,0.5);
m.Visible=false;
m.ZIndex=1;
m.Parent=o;
local j=Instance.new("UICorner");
j.CornerRadius=UDim.new(1,0);
j.Parent=m;
j=Instance.new("UIGradient");
j.Enabled=false;
j.Rotation=0;
j.Parent=m;
local t=Instance.new("UIStroke");
t.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;
t.Thickness=1;
t.Color=h;
t.LineJoinMode=Enum.LineJoinMode.Round;
t.Parent=m;
local G=Instance.new("UIGradient");
G.Enabled=false;
G.Rotation=0;
G.Parent=t;
S.gui=o;
S.frame=m;
S.stroke=t;
S.edge=G;
S.fill=j;
S.size=nil;
S.x=nil;
S.y=nil;
S.col=nil;
S.col2=nil;
S.grad=nil;
S.filled=nil;
S.fcol=nil;
S.fcol2=nil;
S.fgrad=nil;
S.shown=nil;
return true;
end;
K.hide=function(m)local j=m.frame;
if j then
    if m.shown~=false then
        j.Visible=false;
        m.shown=false;
    end;
end;
end;
K.show=function(m,j,S,o,t)if o~=o then
    m:hide();
    return;
elseif  o<=0.5 then
    m:hide();
    return;
end;
if not(m:build())then
    return;
end;
local G,i,Y=m.frame,m.stroke,b(o*2+0.5);
if Y~=m.size then
    m.size=Y;
    G.Size=UDim2.fromOffset(Y,Y);
end;
if j~=m.x or S~=m.y then
    m.x=j;
    m.y=S;
    G.Position=UDim2.fromOffset(j,S);
end;
S,Y,j=t.fov_col,t.fov_col2,t.fov_grad==true;
if j~=m.grad then
    m.grad=j;
    m.col=nil;
    m.col2=nil;
    m.edge.Enabled=j;
    if j then
        i.Color=h;
    end;
end;
if j then
    if S~=m.col or Y~=m.col2 then
        m.col=S;
        m.col2=Y;
        m.edge.Color=ColorSequence.new(S,Y);
    end;
elseif  S~=m.col then
    m.col=S;
    i.Color=S;
end;
j=t.fov_fill==true;
S=j and t.fov_fill_grad==true;
if j~=m.filled or S~=m.fgrad then
    m.filled=j;
    m.fgrad=S;
    m.fcol=nil;
    m.fcol2=nil;
    m.fill.Enabled=S;
    G.BackgroundTransparency=j and 0.65 or 1;
    if S then
        G.BackgroundColor3=h;
    end;
end;
if j then
    o,i=t.fov_fill_col,t.fov_fill_col2;
    if S then
        if o~=m.fcol or i~=m.fcol2 then
            m.fcol=o;
            m.fcol2=i;
            m.fill.Color=ColorSequence.new(o,i);
        end;
    elseif  o~=m.fcol then
        m.fcol=o;
        G.BackgroundColor3=o;
    end;
end;
if m.shown~=true then
    G.Visible=true;
    m.shown=true;
end;
end;
K.destroy=function(m)local j=m.gui;
if j then
    pcall(j.Destroy,j);
end;
m.gui=nil;
m.frame=nil;
m.stroke=nil;
m.edge=nil;
m.fill=nil;
m.shown=nil;
end;
return K;
end;
D.as=function()local m,j,h,b=D.load("b"),D.load("a"),D.load("ar"),D.load("ag");
local K=D.load("al");
local S=m.workspace;
local o=math.tan;
local t=math.rad;
local G=h.new(999);
local function h()local i=K.weapon;
if i then
    if i.IsDestroyed then
        return false;
    elseif  not(i.IsEquipped)then
        return false;
    end;
else
    return false;
end;
local K=i.Properties;
if K then
    if K.Class~="Weapon"then return false;
end;
else
    return false;
end;
return i.Name~="Zeus x27";
end;
m={step=function()if b.on then
    if b.draw_fov then
        if not(h())then
            G:hide();
            return;
        end;
    else
        G:hide();
        return;
    end;
else
    G:hide();
    return;
end;
local h=S.CurrentCamera;
if not(h)then
    return;
end;
local K=tonumber(b.fov)or 0;
if K<=0 then
    G:hide();
    return;
elseif  K>=360 then
    G:hide();
    return;
end;
local S=h.ViewportSize;
local i=o(t(K*0.5))*(S.Y*0.5)/o(t(h.FieldOfView*0.5));
G:show(S.X*0.5,S.Y*0.5,i,b);
end,unload=function()G:destroy();
end
};
j.teardown(m.unload);
return m;
end;
D.at=function()local m,j=D.load("a"),D.load("al");
local h,b=D.load("ao"),{active=nil,weapon=nil,ui=nil};
b.apply=function(K)local S=b.ui;
if not S then
    return;
end;
local function o(t)return S:get("trig."..t,K);
end;
local S=K~=nil;
h.on=S and o("on")or false;
h.team_check=o("team");
h.auto_wall=S and o("aw")or false;
h.auto_revolver=S and o("autorev")or false;
h.auto_switch=S and o("autoswitch")or false;
h.boxes=j.boxes(o("hb"));
h.prefer=o("prefer");
h.min_damage=o("mindmg");
h.wall_min_damage=o("awmindmg");
h.hit_chance=o("hc");
h.draw_fov=S and o("dfov")or false;
h.fov_col=o("dfov_col");
h.fov_grad=o("dfov_grad");
h.fov_col2=o("dfov_col2");
h.fov_fill=o("dfov_fill");
h.fov_fill_col=o("dfov_fcol");
h.fov_fill_grad=o("dfov_fgrad");
h.fov_fill_col2=o("dfov_fcol2");
end;
b.refresh=function()b.apply(b.active);
end;
b.activate=function(K)local S=j.find_type(K);
if b.weapon==K then
    if b.active==S then
        return;
    end;
end;
b.weapon=K;
b.active=S;
b.apply(S);
end;
m.teardown(function()b.weapon=nil;
b.active=nil;
b.ui=nil;
h.on=false;
h.draw_fov=false;
end);
return b;
end;
D.au=function()local m,j,h=D.load("b"),D.load("j"),D.load("ag");
local b,K,S=j.camera,m.getups,math.rad;
local o=math.min;
local t=math.max;
local G=math.clamp;
local i,Y,O,T=Vector3.zero;
m,j=type(b)=="table"and rawget(b,"toWeaponFirePosition")or nil,type(b)=="table"and rawget(b,"getWeaponKickRotation")or nil;
if type(m)=="function"and type(j)=="function"and type(K)=="function"then local x,p=pcall(K,m);
local m,A=pcall(K,j);
if x and m and type(p)=="table"and type(A)=="table"then b=nil;
for m,m in A,nil,nil do
    if type(m)=="table"then b=m;
    break;
end;
end;
for m,m in p,nil,nil do
    if type(m)=="function"then Y=m;
else
    if type(m)=="table"and rawget(m,"p")~=nil and rawget(m,"d")~=nil then
        if m==b then
            O=m;
        else
            T=m;
        end;
    else
    end;
end;
end;
else
end;
else
end;
local m={ok=false,origin=i};
m.dir=Vector3.zAxis;
m.up=Vector3.yAxis;
m.right=Vector3.xAxis;
m.half=0;
local function j(b)if Y then
    if O then
        if T then
            local K,x=O.p,T.p;
            O.p,T.p=i,i;
            local i,p=pcall(Y,1);
            O.p,T.p=K,x;
            if i then
                if typeof(p)=="CFrame"then return p;
            end;
        end;
    end;
end;
end;
return b.CFrame;
end;
local function b(K,i,Y)local O=K.Bullet;
if type(O)~="table"then return nil;
elseif  O.IsDestroyed then
    return nil;
end;
local T,x=i.Spread,i.FireModes;
if type(x)=="table"then local p=x.Primary;
p=if i.ShootingOptions=="Revolver"then if Y then
    p
else
    x.Secondary or p
else
    p;
    T=if type(p)=="table"then if type(p.Spread)=="table"then p.Spread
else
    T
else
    T;
else
end;
Y=type(T)=="table"and T.Range;
if typeof(Y)~="NumberRange"then return nil;
end;
local p,A=pcall(O.getBaseSpreadForConfig,O,T);
local M,a=pcall(O.getMovementSpreadForConfig,O,T);
if p then
    if M then
        if type(A)~="number"then return nil;
    elseif  type(a)~="number"then return nil;
end;
else
    return nil;
end;
else
    return nil;
end;
M,p=tonumber(T.MovementMultiplier)or 1,i.AimingOptions=="SniperScope";
x=M==2 and 6 or M==3 and 12 or 15;
M=if h.no_spread and O:getTrueSpread()==0 then
    0
else
    (if p then
        if K.IsAiming then
            A
        else
            if A<x then
                G(x,Y.Min,Y.Max)
            else
                A
            else
                A)+a;
                return o(if p then
                    if K.IsAiming then
                        if K.Name=="AWP"then if tick()-(tonumber(K.ScopeStartTick)or 0)<0.2 then
                            t(M,x)
                        else
                            M
                        else
                            M
                        else
                            M
                        else
                            M,69);
                        end;
                        m.update=function(h,K,o,t)local G=b(h,K,t);
                        if not(G)then
                            m.ok=false;
                            return false;
                        end;
                        h=j(o);
                        m.origin=h.Position;
                        m.dir=h.LookVector;
                        m.up=h.UpVector;
                        m.right=h.RightVector;
                        m.half=S(G*0.5);
                        m.ok=true;
                        return true;
                    end;
                    return m;
                end;
                D.av=function()local m=D.load("b");
                local j,h,b=D.load("f"),D.load("a"),D.load("h");
                local K,S=D.load("j"),D.load("Z");
                local o,t=D.load("L"),D.load("M");
                local G,i=D.load("ai"),D.load("ah");
                local Y=D.load("aj");
                local O=D.load("al");
                local T=D.load("ap");
                local x=D.load("ao");
                local p=D.load("at");
                local A=D.load("au");
                local M=m.lp;
                local a=m.workspace;
                local B=o.probe;
                local N=o.through;
                local o=K.ray_ignore;
                local I=K.fire_ready;
                local K=j.trim;
                local j=G.groups;
                local R=G.group_of;
                local n=G.damage_key;
                local E=G.teams;
                local G=os.clock;
                local d=math.sin;
                local w=math.cos;
                local P=math.tan;
                local r=math.asin;
                local L=math.acos;
                local Z=math.min;
                local X=math.max;
                local q=math.clamp;
                local U=math.ceil;
                local z=math.huge;
                local J=Vector3.zero;
                local y=RaycastParams.new();
                y.FilterType=Enum.RaycastFilterType.Exclude;
                y.IgnoreWater=false;
                y.CollisionGroup="Bullet";
                local f=m.weak();
                local k=m.weak();
                local g,Q,c=m.weak(),{};
                local H,_,s,F=0;
                local v,u,V,e,l=0,0,0,1;
                local C,W,mF=0,J;
                local DF,jF=0,{};
                local function hF()local bF,KF=G(),M.Character;
                if c then
                    if KF==_ then
                        if bF-H<0.5 then
                            local SF=c;
                            return SF;
                        end;
                    end;
                end;
                H,_=bF,KF;
                if type(o)=="function"then local H,bF=pcall(o);
                if H then
                    if type(bF)=="table"then c=bF;
                    return bF;
                end;
            end;
        end;
        local o,H,bF=0,a.CurrentCamera,a:FindFirstChild("Debris");
        if H then
            o=1;
            Q[o]=H;
        else
        end;
        if bF then
            o+=1;
            Q[o]=bF;
        else
        end;
        if KF then
            o+=1;
            Q[o]=KF;
        else
        end;
        c=K(Q,o);
        KF=c;
        return KF;
    end;
    local function o(H)local bF=k[H];
    if bF~=nil then
        return bF,g[H];
    end;
    local bF,KF=i.effective_armor(H);
    k[H]=bF;
    g[H]=KF;
    return bF,KF;
end;
local function i(H,bF,KF,SF)local oF=s;
local tF=oF.DamagePerPart;
local GF=type(tF)=="table"and tF[bF]or 0;
if type(GF)~="number"then return 0;
elseif  GF<=0 then
    return 0;
end;
tF=GF*(tonumber(oF.RangeModifier)or 1)^X(0,KF/100);
tF=if SF>0 then
    tF*(tonumber(oF.WallbangMultiplier)or 1)
else
    tF;
    KF,SF=o(H);
    if KF>0 and(bF~="Head"or SF)then
        GF=tF*q(tonumber(oF.ArmorPenetration)or 1,0,1);
        tF=(X(0,if(tF-GF)*0.5>KF then
            tF-KF/0.5
        else
            GF));
        else
        end;
        KF=e;
        return tF*KF;
    end;
    local function o(H)local bF=H.Name;
    H=R[bF];
    if H then
        return H,n[bF];
    end;
    if bF=="HumanoidRootPart"then H=F.chest and"chest"or"stomach";
    return H,"Torso";
end;
return nil,nil;
end;
local function R(n)return n.Transparency>0 or n.LocalTransparencyModifier>0;
end;
local function n(H,bF,KF,SF,oF,tF)local GF=H.Parent;
H=f[GF];
if H then
    if not(F[bF])then
        return nil;
    end;
else
    return nil;
end;
if i(H,KF,SF,oF)<(tF and x.min_damage or x.wall_min_damage)then
    return nil;
end;
return GF,bF,SF;
end;
local function i(H,bF)local KF=B(H,bF*v,y,c);
local B=KF.instance;
if not(B)then
    return nil;
end;
local y,SF,oF=KF.position,o(B);
if SF then
    return n(B,SF,oF,(y-H).Magnitude,0,true);
end;
y,SF=x.auto_wall,R(B);
if SF then
elseif  y then
else
    return nil;
end;
oF,KF=N(H,bF,V,c,nil,u),0;
for N=1,#oF,2 do
    bF=oF[N];
    B=bF.instance;
    if B then
        local N,oF=o(B);
        if N then
            return n(B,N,oF,(bF.position-H).Magnitude,KF,SF);
        end;
        KF+=1;
        if SF then
            if R(B)then
            else
                if not y then
                    return nil;
                end;
                SF=false;
            end;
        else
        end;
    else
    end;
end;
return nil;
end;
local function o(B,N,R,n)if N:IsDescendantOf(a)then
    if N:GetAttribute("Dead")~=false then
        return false;
    elseif  N:GetAttribute("Invincible")==true then
        return false;
    end;
else
    return false;
end;
if B:GetAttribute("Invincible")==true then
    return false;
elseif  B:GetAttribute("Dead")==true then
    return false;
end;
local y=N:GetAttribute("Health");
if typeof(y)~="number"then return false;
elseif  y<=0 then
    return false;
elseif  Y.shielded(N)then
    return false;
end;
if x.team_check then
    y=B:GetAttribute("Team");
    if R then
        if y then
            if E[R]then
                if not(E[y])then
                    return false;
                end;
            else
                return false;
            end;
        else
            return false;
        end;
    else
        return false;
    end;
    if not(n)then
        if R==y then
            return false;
        end;
    end;
end;
return true;
end;
local function B(N,R,n)table.clear(f);
local E,y,H,bF,KF=v+5,M:GetAttribute("Team"),a:GetAttribute("Gamemode")=="Deathmatch",b.all();
local b,SF,oF=0,z,0;
for z=1,KF,1 do
    local KF=bF[z];
    if KF~=M then
        z=KF.Character;
        local bF=z and Y.part(z,"HumanoidRootPart");
        if bF then
            local tF=bF.Position-N;
            local N=tF.Magnitude;
            if N>0.5 then
                if N<=E then
                    local E=L(q(R:Dot(tF)/N,-1,1));
                    if E<=n+r(Z(1,4.5/N))then
                        if o(KF,z,y,H)then
                            f[z]=KF;
                            b=if N>b then
                                N
                            else
                                b;
                                if E<SF then
                                    SF,oF=E,N;
                                else
                                end;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                else
                end;
            else
            end;
        else
        end;
    end;
    return b,oF;
end;
local function b(o,N,R,n,E,z)local y,H,bF,KF,SF=A.up,A.right,d(R),w(R),true;
for oF=1,n,1 do
    R=(oF-E)*6.283185307179586/n;
    local n,n=i(o,N*KF+(y*w(R)+H*d(R))*bF);
    if not(n)then
        return false,false;
    end;
    SF=if n~=z then
        false
    else
        SF;
    end;
    return true,SF;
end;
local function o(N,R,n,E,z,y,H)local bF,KF,SF,oF=A.up,A.right,z-1.0E-6,q(U(E*P(n)/0.3),2,6);
local tF,GF,iF,YF=1/oF,1,0;
z=0;
for OF=oF,1,-1 do
    local oF=(OF-0.5)*n*tF;
    local n,TF,xF=d(oF),w(oF),q(U(E*P(oF)*6.283185307179586/0.3),6,24);
    local E,pF=tF/xF,OF%2*0.5;
    for tF=1,xF,1 do
        OF=(tF-pF)*6.283185307179586/xF;
        GF-=E;
        tF,oF=i(N,R*TF+(bF*w(OF)+KF*d(OF))*n);
        if tF then
            iF,YF,z=iF+E,YF or tF,if oF==y then
                z+E
            else
                z;
            else
            end;
            if iF+GF<SF then
                return nil,false;
            end;
            if H then
                if z>=SF then
                    return YF,true;
                elseif  iF>=SF then
                    if z+GF<SF then
                        return YF,false;
                    end;
                end;
            elseif  iF>=SF then
                return YF,true;
            end;
        end;
    end;
    if iF>=SF then
        return YF,if H then
            z>=SF
        else
            not H;
        end;
        return nil,false;
    end;
    local function N(R)local n=G();
    local E=n-C;
    if l then
        if E>0 then
            if E<0.1 then
                local d=W;
                W=d:Lerp(l:Cross(R)/E,Z(E/0.05,1));
            else
                W=J;
            end;
        else
            W=J;
        end;
    else
        W=J;
    end;
    l,C=R,n;
end;
local function R(n,E,d,w,z,y)local H,C,bF,KF,SF=W:Cross(d),w*y,j[z],0.15;
for j=1,#bF,1 do
    y=Y.part(n,bF[j]);
    if y then
        w=y.Position-E;
        j=w.Magnitude;
        if j>0.5 then
            local oF=y.Size;
            local tF=r(Z(1,Z(oF.X,oF.Y,oF.Z)*0.5/j));
            if tF>=C then
                oF=w/j;
                local j=q(d:Dot(oF),-1,1);
                local w,r=L(j)+C-tF,oF-d*j;
                j=r.Magnitude;
                if w>0 then
                    if j>1.0E-6 then
                        local d=H:Dot(r)/j;
                        if d>0 then
                            if w<=KF*d then
                                local j=w/d;
                                KF,SF=j,oF;
                            else
                            end;
                        else
                        end;
                    else
                    end;
                else
                end;
            else
            end;
        else
        end;
    else
    end;
end;
if not(SF)then
    mF=nil;
    return false;
end;
H=G();
if mF then
    if H-DF>0.1 then
        mF=H;
    end;
else
    mF=H;
end;
DF=H;
if H-mF+KF>0.15 then
    return false;
end;
bF,y=i(E,SF);
return bF==n and y==z;
end;
local function j(n,E,d)local w,r,L,Z=A.dir,A.half,t.origin(d);
L,s=if Z then
    L
else
    A.origin,n;
    F=x.boxes;
    v=tonumber(n.Range)or 500;
    d,Z=B(L,w,r);
    if d<=0 then
        return false;
    end;
    table.clear(k);
    table.clear(g);
    hF();
    u=d+6;
    V=tonumber(n.Penetration)or 0;
    e=X(tonumber(n.BulletsPerShot)or 1,1);
    n=x.prefer;
    local t,B,z,y=F[n]==true,i(L,w);
    d=y or Z;
    y=d*P(r);
    if E>=0.999999 or y<=0.02 then
        if not(B)then
            return false;
        end;
        Z=z==n;
        if y>0.02 then
            local i=q(U(y*6.283185307179586/0.3),6,24);
            local P,H=b(L,w,r,i,0,n);
            if not(P)then
                return false;
            end;
            Z=Z and H;
            if y>0.45 then
                H,P=b(L,w,r*0.5,X(4,U(i*0.5)),0.5,n);
                if not H then
                    return false;
                end;
                Z=Z and P;
            else
            end;
        else
        end;
        if Z then
            return true;
        elseif  t then
        else
            return true;
        end;
        return not R(B,L,w,r,n,E);
    end;
    z,Z=o(L,w,r,d,E,n,t);
    if not z then
        return false;
    end;
    if Z then
        return true;
    end;
    return not R(B or z,L,w,r,n,E);
end;
local function b(o,t)if o.IsShooting then
    return false;
elseif  o.IsBurstShooting then
    return false;
elseif  o.IsAdjustingSuppressor then
    return false;
end;
if o.IsChargeFiring then
    if not(T.held(o))then
        return false;
    end;
end;
if o.IsReloading then
    if t.MuzzleType~="ShotGun"then return false;
end;
end;
t=o.Rounds;
if type(t)~="number"then return false;
elseif  t<=0 then
    return false;
end;
if S.manual[o]then
    return false;
elseif  S.forcing[o]then
    return false;
elseif  S.has_pending(o)then
    return false;
end;
return not S.held();
end;
local function o(t,i,B)local R,n,E,d,w=tonumber(t.ShotSeq),tonumber(t.Rounds),if B then
    T.fire(t)
else
    if i.ShootingOptions=="Revolver"then T.slam(t)
else
    m.plain(t.shoot,t),tonumber(t.ShotSeq),tonumber(t.Rounds);
    t=R and d and d>R;
    t=t or(if n then
        if w then
            w<n
        else
            t
        else
            t);
            if E then
                if t then
                    S.last_shot=G();
                end;
            end;
        end;
        local function m()if not(I)then
            return false;
        end;
        local t=O.ensure();
        p.activate(t);
        if x.on then
            if not(t)then
                return false;
            end;
        else
            return false;
        end;
        local i=t.Properties;
        if type(i)~="table"then return false;
    elseif  i.Class~="Weapon"then return false;
elseif  t.Name=="Zeus x27"then return false;
end;
local O=a.CurrentCamera;
if O then
    if not(Y.alive(M.Character))then
        return false;
    end;
else
    return false;
end;
local Y,p,M=i.ShootingOptions=="Revolver",x.auto_revolver and not x.auto_switch,T.ready(t);
local a=(if M then
    not M
else
    Y)and(p or not T.can_slam(t,G()));
    if not(A.update(t,i,O,M or a))then
        return false;
    end;
    N(A.dir);
    local B=q((tonumber(x.hit_chance)or 100)*0.01,0.01,1);
    if a then
        if not(p)then
            if T.held(t)then
                if not(S.held())then
                    if j(i,B,O)then
                        T.engage(t,G());
                    end;
                end;
            end;
        end;
        return true;
    end;
    if b(t,i)then
        if j(i,B,O)then
            if Y then
                T.spot(G());
            end;
            o(t,i,M);
        end;
    end;
    return true;
end;
jF.step=function()A.ok=false;
if not(m())then
    l,mF,W=nil,nil,J;
end;
end;
h.teardown(function()A.ok=false;
table.clear(f);
table.clear(k);
table.clear(g);
K(Q,0);
c,_,s,F,l,mF,W=nil,nil,nil,nil,nil,nil,J;
end);
return jF;
end;
D.aw=function()local m,j,h,b=D.load("b"),D.load("a"),D.load("ar"),D.load("ao");
local K=D.load("au");
local S=m.workspace;
local m=math.tan;
local o=math.rad;
local t=math.max;
local G=h.new(999);
h={step=function()if b.on then
    if b.draw_fov then
        if not(K.ok)then
            G:hide();
            return;
        end;
    else
        G:hide();
        return;
    end;
else
    G:hide();
    return;
end;
local i=S.CurrentCamera;
if not(i)then
    return;
end;
local S=i.ViewportSize;
local Y,O,T,x=m(K.half)*(S.Y*0.5)/m(o(i.FieldOfView*0.5)),S.X*0.5,S.Y*0.5,i:WorldToViewportPoint(K.origin+K.dir*100);
if x.Z>0 then
    O,T=x.X,x.Y;
else
end;
G:show(O,T,t(Y,2),b);
end,unload=function()G:destroy();
end
};
j.teardown(h.unload);
return h;
end;
D.ax=function()local m=D.load("b");
local j,h=D.load("a"),D.load("j");
local b=h.skins;
local K,S,o,t,G=h.data,h.skin_info,h.weapon_props,h.viewmodel,m.lp;
local i,Y,O,T,x,p=m.newc,m.getups,m.info,{"GetCameraModel","GetCharacterModel","GetWorldModel","GetBaseWeaponModel","GetMagazine","GetItemIconImage","GetSkinInformation"},{knife={t={model="Stock",skin="Stock",wear=0,stat=false},ct={model="Stock",skin="Stock",wear=0,stat=false}},glove={t={model="Stock",skin="Stock"},ct={model="Stock",skin="Stock"}}},false;
local function A()p=x.knife.t.model~="Stock"or x.knife.ct.model~="Stock"or x.glove.t.model~="Stock"or x.glove.ct.model~="Stock";
end;
local M,a={["T Knife_Stock"]={"knife","t"},["CT Knife_Stock"]={"knife","ct"},["T Glove_Stock"]={"glove","t"},["CT Glove_Stock"]={"glove","ct"}},{["T Knife"]={"knife","t"},["CT Knife"]={"knife","ct"},["T Glove"]={"glove","t"},["CT Glove"]={"glove","ct"}};
local function B(N,I)local R=N[I];
if R then
    return x[R[1]][R[2]],R[1];
end;
return nil,nil;
end;
local N,I;
if type(K)=="table"then if type(K.Get)=="function"then if type(Y)=="function"then local R,n=pcall(Y,K.Get);
if R then
    if type(n)=="table"then local K=n[1];
    N=K;
else
end;
else
end;
else
end;
else
end;
I=N;
else
    I=N;
end;
local function K()if p then
    if not(I)then
        return;
    end;
else
    return;
end;
local N=I[G];
local I=N and N.Inventory;
if type(I)~="table"then return;
end;
for R=1,#I,1 do
    N=I[R];
    local I,R=B(M,N._id);
    if I then
        if I.model~="Stock"then N.Name=I.model;
        N.Skin=I.skin~="Stock"and I.skin or"Stock";
        N.Float=tonumber(I.wear)or 0;
        N.StatTrack=R=="knife"and I.stat==true;
    else
        N.Name=tostring(N._id):gsub("_Stock$","");
        N.Skin="Stock";
        N.Float=0;
        N.StatTrack=false;
    end;
    N.NameTag=false;
    N.Charm=false;
    N.Stickers={};
end;
end;
end;
j.connect(m.run.Heartbeat,K);
if type(o)=="function"then local N;
N=j.detour(o,i(function(I,...)local R=B(a,I);
if R then
    if R.model~="Stock"then return N(R.model,...);
end;
end;
return N(I,...);
end));
end;
local N;
if type(b)=="table"then if type(b.ObserveItemStockSchemas)=="function"then h,o=pcall(b.ObserveItemStockSchemas,function(I)if type(I)=="table"then N=I;
end;
end);
if h then
    j.adopt(o);
end;
end;
end;
if type(b)=="table"then for I=1,#T,1 do
    h=T[I];
    if type(b[h])=="function"then j.field(b,h,function(I)return function(R,n,...)local E=B(a,R);
    if E then
        if E.model~="Stock"then local d=E.skin~="Stock"and E.skin or n;
        return I(E.model,d,...);
    end;
end;
return I(R,n,...);
end;
end);
end;
end;
end;
local function I()if type(O)~="function"then return false;
end;
local R,n=pcall(O,3,"s");
return R and type(n)=="string"and n:find("Viewmodel",1,true)~=nil;
end;
if type(b)=="table"then if type(b.GetGloves)=="function"then j.field(b,"GetGloves",function(R)return function(n,E,...)local d=B(a,n);
if d then
    if d.model~="Stock"then if I()then
        return R(d.model,d.skin~="Stock"and d.skin or E,...);
    end;
end;
end;
return R(n,E,...);
end;
end);
end;
end;
local function I()return G:GetAttribute("Team")=="Counter-Terrorists"and"ct"or"t";
end;
local function G(R)local n,E=B(a,R);
local a,R=if E=="knife"then if n.model~="Stock"then n.model.."/"..tostring(n.skin).."/"..tostring(n.wear).."/"..tostring(n.stat)
else
    nil
else
    nil,x.glove[I()];
    return if R.model~="Stock"then(a and a.."/"or"")..R.model.."/"..tostring(R.skin)
else
    a;
end;
if type(t)=="table"and type(Y)=="function"and type(O)=="function"then T,h={"claim","new"};
for a,R in T,nil,nil do
    K=rawget(t,R);
    if type(K)=="function"then R,o=pcall(Y,K);
    if R then
        if type(o)=="table"then a=h;
        for t,Y in o,nil,nil do
            if type(Y)=="function"then if O(Y,"n")=="getCarryOverKey"then local o;
            if a then
                o=a;
            else
                local O=Y;
                o=function(Y,T,R,...)local n=O(Y,T,R,...);
                if type(n)=="string"then if p then
                    R=G(type(Y)=="table"and Y.ViewmodelCameraWeapon or T);
                    n=if R then
                        n.."|"..R
                    else
                        n;
                    else
                    end;
                else
                end;
                return n;
            end;
        end;
        j.upvalue(K,t,o);
        a=o;
    else
    end;
else
end;
end;
h=a;
else
end;
else
end;
else
end;
end;
end;
if type(S)=="function"then local h;
h=j.detour(S,i(function(j,...)if type(j)=="table"then local K,S=B(M,j._id);
if K then
    if K.model~="Stock"then local o=table.clone(j);
    o.Name=K.model;
    o.Skin=K.skin~="Stock"and K.skin or j.Skin;
    o.Float=tonumber(K.wear)or j.Float;
    if S=="knife"then o.StatTrack=K.stat==true;
end;
return h(o,...);
end;
end;
end;
return h(j,...);
end));
end;
local j,h,K,S={sel=x},{knife={t="T Knife",ct="CT Knife"},glove={t="T Glove",ct="CT Glove"}},{knife="Melee",glove="Glove"},{knife={"Butterfly Knife","Karambit","M9 Bayonet","Flip Knife","Gut Knife","Skeleton Knife","Stiletto Knife","LightSaber"},glove={"Sports Gloves","Driver Gloves","Operator Gloves","Hand Wraps"}};
local function o(t)return(tostring(t):gsub("_PATTERN_(%d+)"," #%1"):gsub("_"," "));
end;
local function t(G)local i,Y=tostring,function(O)return string.format("%06d",tonumber(O)or 0);
end;
return(i(G):gsub("%d+",Y):lower());
end;
local function G(i)if type(b)=="table"and type(b.GetAllSkinsForWeapon)=="function"then local Y,O=pcall(b.GetAllSkinsForWeapon,i);
if Y and type(O)=="table"then for Y=1,#O,1 do
    local T=O[Y];
    if type(T)=="table"then if T.skin=="Stock"then return T;
end;
end;
end;
end;
end;
local Y=m.module(m.storage,"Database","Custom","Weapons",i);
i=type(Y)=="table"and(Y.Icon or Y.ReverseIcon)or nil;
if type(i)=="string"then if i~=""then return{imageAssetId=i};
end;
end;
return nil;
end;
local function m(i,Y)if type(i)~="table"then return nil,false;
end;
local O=i.wearImages;
if type(O)=="table"then if#O>0 then
    if type(b.GetWearImageForFloat)=="function"then local T,p=pcall(b.GetWearImageForFloat,i,tonumber(Y)or 0);
    if T then
        if type(p)=="string"then if p~=""then return p,true;
    end;
end;
end;
end;
local T=O[1];
if type(T)=="table"then if type(T.assetId)=="string"then if T.assetId~=""then return T.assetId,true;
end;
end;
end;
end;
end;
Y=i.imageAssetId;
if type(Y)=="string"then if Y~=""then return Y,false;
end;
end;
return nil,false;
end;
j.models=function(i)local Y,O,T=S[i]or{},K[i],{};
if type(N)=="table"and O then
    i=N;
    for K,S in i,nil,nil do
        if type(K)=="string"and type(S)=="table"then for i,i in S,nil,nil do
            if type(i)=="table"then if i.type==O then
                if i.isEnabled then
                    if i.skin~="Stock"then T[#T+1]=K;
                    break;
                end;
            end;
        end;
    end;
end;
end;
end;
end;
if#T==0 then
    T=table.clone(Y);
else
    local K={};
    for S=1,#Y,1 do
        K[Y[S]]=S;
    end;
    table.sort(T,function(S,i)local Y,O=K[S]or math.huge,K[i]or math.huge;
    if Y~=O then
        return Y<O;
    end;
    return S<i;
end);
end;
table.insert(T,1,"Stock");
return T;
end;
j.cards=function(K,S,i)local Y={};
if S==nil or S=="Stock"then local O=h[K]and h[K][I()];
local h,T=m(O and G(O),0);
Y[1]={value="Stock",name="Stock",image=h,crop=T};
return Y;
end;
if K=="knife"then local h,O=m(G(S),0);
Y[1]={value="Stock",name="Stock",image=h,crop=O};
end;
if type(b)~="table"then return Y;
elseif  type(b.GetAllSkinsForWeapon)~="function"then return Y;
end;
local h,G=pcall(b.GetAllSkinsForWeapon,S);
if h then
    if type(G)~="table"then return Y;
end;
else
    return Y;
end;
S={};
for b=1,#G,1 do
    h=G[b];
    if type(h)=="table"then if h.isEnabled then
        if type(h.skin)=="string"then if h.skin~="Stock"then b,K=#S+1,{entry=h};
        K.key,S[b]=t(h.skin),K;
    end;
end;
end;
end;
end;
table.sort(S,function(b,t)return b.key<t.key;
end);
for b=1,#S,1 do
    K=S[b].entry;
    h,G=m(K,i);
    local m,b=#Y+1,{value=K.skin};
    b.name,b.image,b.crop,Y[m]=o(K.skin),h,G,b;
end;
return Y;
end;
j.set=function(m,h,b)local K=x[m];
K.t[h]=b;
K.ct[h]=b;
A();
end;
return j;
end;
D.ay=function()local m=D.load("b");
local j,h=D.load("q"),D.load("a");
local b,K=D.load("j"),j.world;
local S=m.lp;
local o=b.inventory;
local t=b.char_resolver;
local G=b.crosshair;
local i,Y,O,T,x=b.runstep,{},{};
local b,p,A=false;
local M=0;
local function a()if K.force_xhair then
    if not(t.isAliveCharacter(S.Character))then
        return;
    end;
else
    return;
end;
local S=o.peekCurrentEquippedForMovement();
local o=type(S)=="table"and rawget(S,"Properties");
if type(o)~="table"then return;
elseif  S.IsEquipped~=true then
    return;
elseif  o.Class~="Weapon"then return;
elseif  o.ShowCrosshair~=false then
    return;
end;
local t=Y[o];
if t then
else
    t=table.freeze(setmetatable({ShowCrosshair=true},{__index=o}));
    Y[o]=t;
end;
rawset(S,"Properties",t);
T,x=S,o;
end;
local function S()local o,t=T,x;
if not(o)then
    return;
end;
T,x=nil,nil;
if rawget(o,"Properties")==Y[t]then
    rawset(o,"Properties",t);
end;
end;
local function o(t)if A then
    local T=A;
    return T;
end;
if type(t)~="function"then return nil;
end;
local T=loadstring("local run, enter, leave, guard, raise = ...\10return function(...)\10\9guard(enter)\10\9local ok, err = guard(run, ...)\10\9guard(leave)\10\9if not ok then\10\9\9raise(err, 0)\10\9end\10end","=bs_xhair");
if type(T)~="function"then return nil;
end;
setfenv(T,{});
local x;
x,p=T(t,a,S,pcall,error),t;
A=x;
T=A;
return T;
end;
local function t()local T,x=type(i)=="table"and rawget(i,"Unbind"),m.getups;
if type(T)~="function"then return nil;
elseif  type(x)~="function"then return nil;
end;
local i,a=pcall(x,T);
if i then
    if type(a)~="table"then return nil;
end;
else
    return nil;
end;
for i,i in a,nil,nil do
    T=type(i)=="table"and rawget(i,"RenderStepped");
    i=type(T)=="table"and rawget(T,"BindingsByName");
    if type(i)=="table"then return i;
end;
end;
return nil;
end;
local function i()if not(A)then
    return;
end;
local T=t();
local t=T and rawget(T,"UI.Crosshair.Update");
if type(t)~="table"then return;
elseif  t.Callback==A then
    return;
elseif  type(t.Callback)~="function"then return;
end;
t.Callback=A;
if not(O[t])then
    O[t]=true;
    h.teardown(function()if t.Callback==A then
        t.Callback=p;
    end;
end);
end;
end;
local function t()if b then
    return;
elseif  type(G)~="table"then return;
elseif  type(setfenv)~="function"then return;
end;
b=true;
h.field(G,"UpdateCrosshair",o);
i();
h.connect(m.run.Heartbeat,function()if not(K.force_xhair)then
    return;
end;
local m=os.clock();
if m<M then
    return;
end;
M=m+1;
i();
end);
end;
j={set=function(m)K.force_xhair=m==true;
if K.force_xhair then
    t();
end;
end
};
h.teardown(function()K.force_xhair=false;
S();
table.clear(Y);
end);
return j;
end;
D.az=function()local m,j,h,b=D.load("q"),D.load("e"),D.load("ay"),D.load("X");
local K=m.world;
local S=m.white;
m=j.tabs.visuals;
local function o(t)return function(G)K[t]=G;
end;
end;
j=m:page("world");
local t,G,i,Y,O=j:section({name="lighting"}),j:section({name="sky"}),j:section({name="grenades",side=2}),j:section({name="bullets",side=2}),j:section({name="bomb",side=2});
j=t:toggle({name="time",flag="world.time",cb=o("time")});
j:slider({flag="world.time_hour",min=0,max=24,dec=1,default=12,suffix="h",cb=o("time_hour")}):dep(j);
j=t:toggle({name="fog",flag="world.fog",cb=o("fog")});
j:color({flag="world.fog_color",default=S,cb=o("fog_col")});
local T=j:settings();
T:slider({name="start",flag="world.fog_start",min=0,max=1000,cb=o("fog_start")});
T:slider({name="end",flag="world.fog_end",min=50,max=5000,default=500,cb=o("fog_end")});
t:toggle({name="ambient",flag="world.ambient",cb=o("ambient")}):color({flag="world.ambient_color",default=S,cb=o("ambient_col")});
j=t:toggle({name="fullbright",flag="world.fullbright",cb=o("fullbright")});
j:color({flag="world.fullbright_color",default=S,cb=o("fb_col")});
j:slider({flag="world.fullbright_brightness",min=0,max=500,default=200,suffix="%",cb=o("fb_power")}):dep(j);
T=t:toggle({name="exposure",flag="world.exposure",cb=o("exposure")});
T:slider({flag="world.exposure_value",min=-300,max=300,default=0,suffix="%",cb=o("exposure_val")}):dep(T);
T=t:toggle({name="bloom",flag="world.bloom",cb=o("bloom")}):settings();
T:slider({name="intensity",flag="world.bloom_intensity",min=0,max=400,default=100,suffix="%",cb=o("bloom_power")});
T:slider({name="size",flag="world.bloom_size",min=1,max=100,default=24,cb=o("bloom_size")});
T:slider({name="threshold",flag="world.bloom_threshold",min=0,max=500,default=200,suffix="%",cb=o("bloom_limit")});
T=t:toggle({name="color correction",flag="world.color_correction",cb=o("cc")});
T:color({flag="world.color_correction_tint",default=S,cb=o("cc_tint")});
j=T:settings();
j:slider({name="saturation",flag="world.color_correction_saturation",min=-100,max=200,default=0,suffix="%",cb=o("cc_sat")});
j:slider({name="brightness",flag="world.color_correction_brightness",min=-100,max=100,default=0,suffix="%",cb=o("cc_bright")});
j:slider({name="contrast",flag="world.color_correction_contrast",min=-100,max=200,default=0,suffix="%",cb=o("cc_contrast")});
t:toggle({name="no shadows",flag="world.no_shadows",cb=o("no_shadows")});
G:toggle({name="skybox",flag="world.skybox",cb=o("sky")}):dropdown({flag="world.skybox_preset",values={"jungle","blossom","red night","purple","foggy","galaxy","anime","minecraft","grey sky","chill gray","overcast","pink sky","sunset","night","evening","cloudy skies","elegant morning","fade blue","neptune","night sky","setting sun","vaporwave","white sky","black sky","cyan sky"},cb=o("sky_preset")});
local function saveExtra()
    if type(writefile)~="function" then return end
    local g=getgenv();
    local c=g._bs_hat_col;
    local tc=g._bs_hat_trail_col;
    local ok,body=pcall(function()
        return game:GetService("HttpService"):JSONEncode({
            aspect=g._bs_aspect==true,
            aspect_pct=math.floor(((tonumber(g._bs_aspect_scale) or 1)*100)+0.5),
            cam_fov=g._bs_cam_fov==true,
            cam_fov_val=tonumber(g._bs_cam_fov_val) or 90,
            hat=g._bs_hat==true,
            hat_r=c and c.R or 120/255,
            hat_g=c and c.G or 200/255,
            hat_b=c and c.B or 1,
            hat_tr=math.floor(((tonumber(g._bs_hat_transp) or 0.15)*100)+0.5),
            hat_sz=math.floor(((tonumber(g._bs_hat_size) or 1.4)*100)+0.5),
            hat_ht=math.floor(((tonumber(g._bs_hat_height) or 1.15)*100)+0.5),
            hat_trail=g._bs_hat_trail~=false,
            hat_tr_r=tc and tc.R or 1,
            hat_tr_g=tc and tc.G or 120/255,
            hat_tr_b=tc and tc.B or 200/255,
            feet=g._bs_feet==true,
            feet_r=(g._bs_feet_col and g._bs_feet_col.R) or 140/255,
            feet_g=(g._bs_feet_col and g._bs_feet_col.G) or 210/255,
            feet_b=(g._bs_feet_col and g._bs_feet_col.B) or 1,
            feet_life=math.floor(((tonumber(g._bs_feet_life) or 0.45)*100)+0.5),
            jc=g._bs_jc==true,
            jc_r=(g._bs_jc_col and g._bs_jc_col.R) or 180/255,
            jc_g=(g._bs_jc_col and g._bs_jc_col.G) or 220/255,
            jc_b=(g._bs_jc_col and g._bs_jc_col.B) or 1,
            jc_sz=tonumber(g._bs_jc_size) or 7,
            scope_x=g._bs_scope_xhair==true,
            scope_style=tostring(g._bs_scope_style or "CS"),
            scope_r=(g._bs_scope_col and g._bs_scope_col.R) or 1,
            scope_g=(g._bs_scope_col and g._bs_scope_col.G) or 1,
            scope_b=(g._bs_scope_col and g._bs_scope_col.B) or 1,
            gun_x=g._bs_gun_xhair==true,
            hip_style=tostring(g._bs_hip_style or "Auto"),
            hip_r=(g._bs_hip_col and g._bs_hip_col.R) or 0,
            hip_g=(g._bs_hip_col and g._bs_hip_col.G) or 1,
            hip_b=(g._bs_hip_col and g._bs_hip_col.B) or 140/255,
            xlen=tonumber(g._bs_xhair_len) or 60,
            xgap=tonumber(g._bs_xhair_gap) or 8,
            xthick=tonumber(g._bs_xhair_thick) or 1,
            emote=g._bs_emote==true,
            emote_name=tostring(g._bs_emote_name or "wave"),
            model=g._bs_model==true,
            model_name=tostring(g._bs_model_name or "enderman"),
            peek=g._bs_peek==true,
            peek_dist=tonumber(g._bs_peek_dist) or 3,
            peek_left=g._bs_peek_left==true,
            peek_key=tostring(g._bs_peek_key or "LeftAlt"),
            dt_fast=g._bs_dt_fast==true
        });
    end);
    if ok and type(body)=="string" then
        pcall(writefile,"shitaro_bs_extra.json",body);
    end;
end;
local aspectTg=G:toggle({name="aspect ratio",flag="world.aspect",cb=function(v) o("aspect")(v); local g=getgenv(); g._bs_aspect=v==true; saveExtra(); end});
local aspectSl=aspectTg:slider({flag="world.aspect_scale",min=50,max=150,default=100,suffix="%",cb=function(v) o("aspect_scale")(v/100); getgenv()._bs_aspect_scale=v/100; saveExtra(); end});
local fovTg=G:toggle({name="camera fov",flag="world.cam_fov",cb=function(v) o("cam_fov")(v); getgenv()._bs_cam_fov=v==true; saveExtra(); end});
local fovSl=fovTg:slider({flag="world.cam_fov_val",min=50,max=120,default=90,cb=function(v) o("cam_fov_val")(v); getgenv()._bs_cam_fov_val=v; saveExtra(); end});
local function hatApply()
    local fn=getgenv()._bs_hat_apply;
    if type(fn)=="function" then fn(); end
end;
local hatTg=G:toggle({name="china hat",flag="world.hat",cb=function(v) o("hat")(v); getgenv()._bs_hat=v==true; hatApply(); saveExtra(); end});
local hatCol=hatTg:color({flag="world.hat_col",default=Color3.fromRGB(120,200,255),cb=function(c) getgenv()._bs_hat_col=c; hatApply(); saveExtra(); end});
local hatSet=hatTg:settings();
local hatTr=hatSet:slider({name="transparency",flag="world.hat_transp",min=0,max=95,default=15,suffix="%",cb=function(v) getgenv()._bs_hat_transp=v/100; local inst=getgenv()._bs_hat_inst; if inst then inst.Transparency=v/100; end; saveExtra(); end});
local hatSz=hatSet:slider({name="size",flag="world.hat_size",min=60,max=300,default=140,suffix="%",cb=function(v) getgenv()._bs_hat_size=v/100; hatApply(); saveExtra(); end});
local hatHt=hatSet:slider({name="height",flag="world.hat_height",min=40,max=250,default=115,suffix="%",cb=function(v) getgenv()._bs_hat_height=v/100; hatApply(); saveExtra(); end});
local hatTrailTg=hatSet:toggle({name="trail",flag="world.hat_trail",default=true,cb=function(v) getgenv()._bs_hat_trail=v==true; hatApply(); saveExtra(); end});
local hatTrailCol=hatTrailTg:color({flag="world.hat_trail_col",default=Color3.fromRGB(255,120,200),cb=function(c) getgenv()._bs_hat_trail_col=c; local tr=getgenv()._bs_hat_trail_obj; if tr then tr.Color=ColorSequence.new(c); end; saveExtra(); end});
local function extrasApply(kind)
    local fn=getgenv()._bs_extras_apply;
    if type(fn)=="function" then fn(kind); end
end;
local XSTYLES={"Line","Gradient","Cross","Dot","T","CS","Mountain","Circle"};
local feetTg=G:toggle({name="foot trails",flag="world.feet",cb=function(v) getgenv()._bs_feet=v==true; extrasApply("feet"); saveExtra(); end});
local feetCol=feetTg:color({flag="world.feet_col",default=Color3.fromRGB(140,210,255),cb=function(c) getgenv()._bs_feet_col=c; extrasApply("feet"); saveExtra(); end});
local feetLife=feetTg:settings():slider({name="life",flag="world.feet_life",min=20,max=150,default=45,suffix="%",cb=function(v) getgenv()._bs_feet_life=v/100; extrasApply("feet"); saveExtra(); end});
local jcTg=G:toggle({name="jump circle",flag="world.jc",cb=function(v) getgenv()._bs_jc=v==true; saveExtra(); end});
local jcCol=jcTg:color({flag="world.jc_col",default=Color3.fromRGB(180,220,255),cb=function(c) getgenv()._bs_jc_col=c; saveExtra(); end});
local jcSz=jcTg:settings():slider({name="size",flag="world.jc_size",min=3,max=24,default=7,cb=function(v) getgenv()._bs_jc_size=v; saveExtra(); end});
local scopeTg=G:toggle({name="awp crosshair",flag="world.scope_xhair",cb=function(v) getgenv()._bs_scope_xhair=v==true; saveExtra(); end});
local scopeDd=scopeTg:dropdown({flag="world.scope_style",values=XSTYLES,default="CS",cb=function(v) getgenv()._bs_scope_style=v; saveExtra(); end});
local scopeCol=scopeTg:color({flag="world.scope_col",default=Color3.new(1,1,1),cb=function(c) getgenv()._bs_scope_col=c; saveExtra(); end});
local xSet=scopeTg:settings();
local xLen=xSet:slider({name="length",flag="world.xhair_len",min=10,max=100,default=60,cb=function(v) getgenv()._bs_xhair_len=v; saveExtra(); end});
local xGap=xSet:slider({name="gap",flag="world.xhair_gap",min=0,max=40,default=8,cb=function(v) getgenv()._bs_xhair_gap=v; saveExtra(); end});
local xTh=xSet:slider({name="thick",flag="world.xhair_thick",min=1,max=5,default=1,cb=function(v) getgenv()._bs_xhair_thick=v; saveExtra(); end});
local gunTg=G:toggle({name="gun crosshair",flag="world.gun_xhair",cb=function(v) getgenv()._bs_gun_xhair=v==true; saveExtra(); end});
local hipDd=gunTg:dropdown({flag="world.hip_style",values={"Auto","Line","Gradient","Cross","Dot","T","CS","Mountain","Circle"},default="Auto",cb=function(v) getgenv()._bs_hip_style=v; saveExtra(); end});
local hipCol=gunTg:color({flag="world.hip_col",default=Color3.fromRGB(0,255,140),cb=function(c) getgenv()._bs_hip_col=c; saveExtra(); end});
local emTg=G:toggle({name="emote",flag="world.emote",cb=function(v) getgenv()._bs_emote=v==true; extrasApply("emote"); saveExtra(); end});
local emDd=emTg:dropdown({flag="world.emote_name",values={"wave","point","cheer","laugh","dance","dance2","dance3"},default="wave",cb=function(v) getgenv()._bs_emote_name=v; extrasApply("emote"); saveExtra(); end});
local mdTg=G:toggle({name="custom model",flag="world.model",cb=function(v) getgenv()._bs_model=v==true; extrasApply("model"); saveExtra(); end});
local mdDd=mdTg:dropdown({flag="world.model_name",values={"enderman","block"},default="enderman",cb=function(v) getgenv()._bs_model_name=v; extrasApply("model"); saveExtra(); end});
local pkTg=G:toggle({name="lag peek",flag="world.peek",cb=function(v) getgenv()._bs_peek=v==true; extrasApply("peek"); saveExtra(); end});
local pkKey=pkTg:dropdown({flag="world.peek_key",values={"LeftAlt","Q","E","C","V","X"},default="LeftAlt",cb=function(v) getgenv()._bs_peek_key=v; saveExtra(); end});
local pkSet=pkTg:settings();
local pkDist=pkSet:slider({name="studs",flag="world.peek_dist",min=1,max=5,default=3,cb=function(v) getgenv()._bs_peek_dist=v; saveExtra(); end});
local pkLeft=pkSet:toggle({name="peek left",flag="world.peek_left",cb=function(v) getgenv()._bs_peek_left=v==true; saveExtra(); end});
local dtFastTg;
task.defer(function()
    task.wait(1.6);
    if type(readfile)~="function" then return end
    if type(isfile)=="function" and not isfile("shitaro_bs_extra.json") then return end
    local ok,data=pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile("shitaro_bs_extra.json"));
    end);
    if not ok or type(data)~="table" then return end
    if type(data.aspect)=="boolean" then aspectTg:set(data.aspect); end
    if type(data.aspect_pct)=="number" then aspectSl:set(data.aspect_pct); end
    if type(data.cam_fov)=="boolean" then fovTg:set(data.cam_fov); end
    if type(data.cam_fov_val)=="number" then fovSl:set(data.cam_fov_val); end
    if type(data.hat)=="boolean" then hatTg:set(data.hat); end
    if type(data.hat_r)=="number" then
        local col=Color3.new(data.hat_r, data.hat_g or 0, data.hat_b or 0);
        getgenv()._bs_hat_col=col;
        if hatCol and type(hatCol.set)=="function" then
            pcall(function() hatCol:set(col); end);
        end
    end
    if type(data.hat_tr)=="number" then hatTr:set(data.hat_tr); end
    if type(data.hat_sz)=="number" then hatSz:set(data.hat_sz); end
    if type(data.hat_ht)=="number" then hatHt:set(data.hat_ht); end
    if type(data.hat_trail)=="boolean" then hatTrailTg:set(data.hat_trail); end
    if type(data.hat_tr_r)=="number" then
        local col=Color3.new(data.hat_tr_r, data.hat_tr_g or 0, data.hat_tr_b or 0);
        getgenv()._bs_hat_trail_col=col;
        if hatTrailCol and type(hatTrailCol.set)=="function" then
            pcall(function() hatTrailCol:set(col); end);
        end
    end
    local function putCol(el, r, gc, b, key)
        if type(r)~="number" then return end
        local c=Color3.new(r, gc or 0, b or 0);
        getgenv()[key]=c;
        if el and type(el.set)=="function" then pcall(function() el:set(c); end); end
    end
    local function putSet(el, val)
        if val==nil or not el or type(el.set)~="function" then return end
        pcall(function() el:set(val); end);
    end
    if type(data.feet)=="boolean" then feetTg:set(data.feet); end
    putCol(feetCol, data.feet_r, data.feet_g, data.feet_b, "_bs_feet_col");
    if type(data.feet_life)=="number" then feetLife:set(data.feet_life); end
    if type(data.jc)=="boolean" then jcTg:set(data.jc); end
    putCol(jcCol, data.jc_r, data.jc_g, data.jc_b, "_bs_jc_col");
    if type(data.jc_sz)=="number" then jcSz:set(data.jc_sz); end
    if type(data.scope_x)=="boolean" then scopeTg:set(data.scope_x); end
    putSet(scopeDd, data.scope_style);
    putCol(scopeCol, data.scope_r, data.scope_g, data.scope_b, "_bs_scope_col");
    if type(data.xlen)=="number" then xLen:set(data.xlen); end
    if type(data.xgap)=="number" then xGap:set(data.xgap); end
    if type(data.xthick)=="number" then xTh:set(data.xthick); end
    if type(data.gun_x)=="boolean" then gunTg:set(data.gun_x); end
    putSet(hipDd, data.hip_style);
    putCol(hipCol, data.hip_r, data.hip_g, data.hip_b, "_bs_hip_col");
    if type(data.emote)=="boolean" then emTg:set(data.emote); end
    putSet(emDd, data.emote_name);
    if type(data.model)=="boolean" then mdTg:set(data.model); end
    putSet(mdDd, data.model_name);
    if type(data.peek)=="boolean" then pkTg:set(data.peek); end
    putSet(pkKey, data.peek_key);
    if type(data.peek_dist)=="number" then pkDist:set(data.peek_dist); end
    if type(data.peek_left)=="boolean" then pkLeft:set(data.peek_left); end
    if type(data.dt_fast)=="boolean" and dtFastTg then dtFastTg:set(data.dt_fast); end
end);
j=G:toggle({name="effects",flag="world.effects",cb=o("fx")});
j:color({flag="world.effects_color",default=S,cb=o("fx_col")});
j:dropdown({flag="world.effects_type",values={"snow","sakura","stars"},cb=o("fx_type")});
j:settings():slider({name="rate",flag="world.effects_rate",min=20,max=900,default=250,cb=o("fx_rate")});
j=i:toggle({name="trajectory",flag="world.grenade_prediction",cb=o("nade_path")});
j:color({flag="world.grenade_prediction_color",default=S,cb=o("nade_path_col")});
G=j:settings();
G:colorpicker({name="radius",flag="world.grenade_prediction_radius_color",default=S,cb=o("nade_radius_col")});
G:slider({name="thickness",flag="world.grenade_prediction_thickness",min=1,max=4,default=2,suffix="px",cb=o("nade_path_width")});
T=i:toggle({name="zones",flag="world.grenadeareas",cb=o("nade_zones")}):settings();
T:colorpicker({name="smoke",flag="world.smokegrenadeareacolor",default=S,cb=o("smoke_zone_col")});
T:colorpicker({name="smoke icon",flag="world.smokegrenadeareaiconcolor",default=S,cb=o("smoke_zone_icon")});
T:colorpicker({name="molotov",flag="world.molotovgrenadeareacolor",default=S,cb=o("fire_zone_col")});
T:colorpicker({name="molotov icon",flag="world.molotovgrenadeareaiconcolor",default=S,cb=o("fire_zone_icon")});
i:toggle({name="flying",flag="world.flyinggrenades",cb=o("nades_live")}):color({flag="world.flyinggrenadeiconcolor",default=S,cb=o("nade_icon_col")});
i=Y:toggle({name="tracers",flag="world.bullet_tracers",cb=o("tracers")});
i:color({flag="world.tracers_color",default=S,cb=o("tracers_col")});
j=i:settings();
j:slider({name="thickness",flag="world.tracers_thickness",min=1,max=20,default=5,cb=function(i)K.tracers_width=i/100;
end
});
j:slider({name="life",flag="world.tracers_life",min=0.2,max=4,dec=1,default=1.2,suffix="s",cb=o("tracers_life")});
j=Y:toggle({name="impacts",flag="world.impacts",cb=o("impacts")});
j:color({flag="world.impactscolor",default=S,cb=o("impacts_col")});
j:settings():slider({name="life",flag="world.impactslife",min=1,max=30,default=3,suffix="s",cb=o("impacts_life")});
T=O:toggle({name="esp",flag="world.bomb_esp",cb=o("bomb_esp")});
T:color({flag="world.bomb_icon_color",default=S,cb=o("bomb_icon_col")});
O=T:settings();
O:colorpicker({name="timer",flag="world.bomb_timer_color",default=S,cb=o("bomb_timer_col")});
O:toggle({name="timer gradient",flag="world.bomb_timer_gradient",cb=o("bomb_timer_grad")}):color({flag="world.bomb_timer_gradient_color",default=S,cb=o("bomb_timer_grad_col")});
G=m:page("local");
local m,j,i=G:section({name="view"}),G:section({name="crosshair"}),G:section({name="chams",side=2});
Y=m:toggle({name="third person",flag="world.third_person",cb=o("third")});
Y:slider({flag="world.third_person_distance",min=5,max=30,default=10,suffix="st",cb=o("third_dist")}):dep(Y);
t=m:toggle({name="viewmodel",flag="world.hands",cb=o("hands")}):settings();
t:slider({name="x",flag="world.hands_x",min=-100,max=100,default=0,cb=o("hands_x")});
t:slider({name="y",flag="world.hands_y",min=-100,max=100,default=0,cb=o("hands_y")});
t:slider({name="z",flag="world.hands_z",min=-100,max=100,default=0,cb=o("hands_z")});
m:dropdown({name="removals",flag="misc.removals",multi=true,values={"scope","flash","smoke","hands","bullets"},cb=function(m)local t={};
for Y,Y in m,nil,nil do
    t[Y]=true;
end;
b.removals(t);
end
});
G=j:toggle({name="scope",flag="world.scope_xhair",cb=o("xhair")});
G:color({flag="world.scope_xhair_color",default=S,cb=o("xhair_col")});
T=G:settings();
T:slider({name="size",flag="world.scope_xhair_size",min=25,max=200,default=100,suffix="%",cb=o("xhair_size")});
T:slider({name="gap",flag="world.scope_xhair_gap",min=0,max=40,default=6,suffix="px",cb=o("xhair_gap")});
j:toggle({name="force",flag="world.force_xhair",cb=h.set});
T=j:toggle({name="penetration",flag="world.penetration",cb=o("pen")}):settings();
T:colorpicker({name="yes",flag="world.penetrationyes",default=K.pen_yes,cb=o("pen_yes")});
T:colorpicker({name="no",flag="world.penetrationno",default=K.pen_no,cb=o("pen_no")});
T:slider({name="size",flag="world.penetrationsize",min=6,max=36,default=12,suffix="px",cb=o("pen_size")});
local function m(j,b,t,G)local Y=i:toggle({name=j,flag=b,cb=o(t)});
Y:color({flag=b.."_color",default=S,cb=o(t.."_col")});
Y:dropdown({flag=b.."_mat",values=G,cb=o(t.."_mat")});
return Y;
end;
h={"knife","pistols","rifles","snipers","smgs","shotguns","machine guns","grenades","bomb","other"};
m("body","world.local_chams","body_chams",{"forcefield","chrome"});
m("weapon","world.tool_chams","tool_chams",{"forcefield","neon","metal","chrome"}):settings():dropdown({name="apply to",flag="world.tool_chams_filter",multi=true,values=h,default=h,cb=function(j)local h={};
for b,b in j,nil,nil do
    h[b]=true;
end;
K.tool_chams_kinds=h;
end
});
m("hands","world.hand_chams","hand_chams",{"forcefield","neon","metal","chrome"});
return true;
end;
D.aA=function()local m,j,h=D.load("e"),D.load("W"),D.load("U");
local b=j.cfg;
local K,S=h.cfg,{"off","down","up","jitter"};
local function o(t)return function(G)b[t]=G;
end;
end;
j=m.tabs.misc:page("movement");
local b,t=j:section({name="movement"}),j:section({name="anti aim",side=2});
b:toggle({name="bhop",flag="mv.bhop",cb=o("bhop")});
b:toggle({name="auto strafe",flag="mv.strafe",cb=o("strafe")});
b:toggle({name="edge jump",flag="mv.edgejump",cb=o("edge_jump")});
b:toggle({name="jump bug",flag="mv.jumpbug",cb=o("jump_bug")});
b:toggle({name="edge bug",flag="mv.edgebug",cb=o("edge_bug")});
b:toggle({name="slow walk",flag="mv.slowwalk",cb=o("slow_walk")});
b:toggle({name="pixel surf",flag="mv.pixelsurf",cb=o("pixel_surf")});
m=t:toggle({name="enable",flag="aa.on",cb=function(j)K.on=j;
h.reset();
if not(j)then
    h.relax();
end;
end
});
o=t:dropdown({name="yaw",flag="aa.yaw",values={"backward","spin","jitter","off"},cb=function(j)K.yaw=j;
h.reset();
end
}):dep(m);
t:slider({name="jitter",flag="aa.jitter",min=0,max=180,default=45,suffix="\194\176",cb=function(j)K.jitter=j;
end
}):dep(o,"jitter");
t:slider({name="spin speed",flag="aa.spinspeed",min=1,max=90,default=25,cb=function(j)K.spin_rate=j;
end
}):dep(o,"spin");
t:dropdown({name="pitch",flag="aa.pitch",values=S,cb=function(j)K.pitch=j;
if j=="off"then h.relax();
end;
end
}):dep(m);
o=t:toggle({name="spin in air",flag="aa.spinair",cb=function(j)K.air_spin=j;
h.reset();
end
}):dep(m);
o:slider({flag="aa.spinairspeed",min=0,max=90,default=30,sw=56,cb=function(j)K.air_rate=j;
end
}):dep(o);
t:dropdown({name="air pitch",flag="aa.airpitch",values=S,cb=function(j)K.air_pitch=j;
if j=="off"then h.relax();
end;
end
}):dep(o);
local j;
local b=t:toggle({name="manual left",flag="aa.manleft",cb=function(S)if S then
    K.man=-1;
    if j then
        j:set(false);
    end;
elseif  K.man==-1 then
    K.man=0;
end;
end
}):dep(m);
j=t:toggle({name="manual right",flag="aa.manright",cb=function(j)if j then
    K.man=1;
    b:set(false);
elseif  K.man==1 then
    K.man=0;
end;
end
}):dep(m);
t:toggle({name="auto manual",flag="aa.automan",cb=function(j)K.auto=j;
h.reset();
end
}):dep(m);
t:slider({name="manual angle",flag="aa.manangle",min=0,max=180,default=90,suffix="\194\176",cb=function(j)K.ang=j;
end
}):dep(m);
return true;
end;
D.aB=function()local m,j,h=D.load("q"),D.load("e"),D.load("ax");
local b=D.load("ae");
local K=D.load("a");
local S=m.misc;
local o=m.notify;
local t=m.white;
m=j.tabs.misc;
local function G(i)return function(Y)S[i]=Y;
end;
end;
local function i(Y)return function(O)S[Y]=O;
S.buy_dirty=true;
end;
end;
local Y=m:page("utility");
local O,T,x=Y:section({name="combat"}),Y:section({name="bomb"}),Y:section({name="auto buy",side=2});
Y=O:toggle({name="knife bot",flag="misc.kbot",cb=G("knife")});
Y:slider({flag="misc.kbotrange",min=2,max=5,dec=1,default=3.5,suffix="st",sw=56,cb=G("knife_range")}):dep(Y);
Y:settings():toggle({name="heavy swing",flag="misc.kbotheavy",default=true,cb=G("knife_heavy")});
Y=O:toggle({name="zeus bot",flag="misc.zbot",cb=G("zeus")});
Y:slider({flag="misc.zbotrange",min=5,max=13,dec=1,default=12,suffix="st",sw=56,cb=G("zeus_range")}):dep(Y);
O:toggle({name="auto reload",flag="misc.autoreload",cb=G("auto_reload")});
T:toggle({name="auto plant",flag="misc.autoplant",cb=G("auto_plant")});
T:toggle({name="auto defuse",flag="misc.autodefuse",cb=G("auto_defuse")});
G=x:toggle({name="enable",flag="misc.autobuy",cb=i("auto_buy")});
x:dropdown({name="primary",flag="misc.autobuyprimary",values={"none","AK-47","M4A4","M4A1-S","AWP","SG 553","AUG","SSG 08","Galil AR","FAMAS","MAC-10","MP9","MP7","MP5-SD","P90","UMP-45","PP-Bizon","Nova","XM1014","MAG-7","Sawed-Off","M249","Negev"},default="AK-47",cb=i("buy_primary")}):dep(G);
x:dropdown({name="secondary",flag="misc.autobuysecondary",values={"none","USP-S","P2000","Glock-18","P250","Five-SeveN","Tec-9","CZ75-Auto","Dual Berettas","Desert Eagle","R8 Revolver"},default="USP-S",cb=i("buy_secondary")}):dep(G);
x:dropdown({name="grenades",flag="misc.autobuygrenades",multi=true,values={"HE Grenade","Flashbang","Smoke Grenade","Decoy Grenade","Incendiary Grenade","Molotov"},cb=function(Y)S.buy_nades=table.clone(Y);
S.buy_dirty=true;
end
}):dep(G);
x:toggle({name="zeus",flag="misc.autobuyzeus",cb=i("buy_zeus")}):dep(G);
local S=m:page("feedback");
local function m(G,i,Y)local O,T,x=S:section({name=G,side=i}),"misc."..G,o.fx[G];
local S=o.screen[G];
local p=o.marks[G];
local A=o.sounds[G];
i=O:toggle({name="enable",flag=T.."_master",cb=function(M)o.master[G]=M;
end
});
O:toggle({name="log",flag=T.."_notify",cb=function(M)o.log[G]=M;
end
}):dep(i);
O:toggle({name="effect",flag=T.."_effect",cb=function(M)x.on=M;
end
}):dep(i):color({flag=T.."_effect_color",default=x.col,cb=function(M)x.col=M;
end
});
local x=O:toggle({name="health shot",flag=T.."_screen",cb=function(M)S.on=M;
end
}):dep(i);
x:color({flag=T.."_screen_color",default=S.col,cb=function(M)S.col=M;
end
});
x:slider({flag=T.."_screen_power",min=10,max=200,default=100,suffix="%",sw=56,cb=function(M)S.power=M;
end
}):dep(x);
x=O:toggle({name="marker",flag=T.."_marker",cb=function(S)p.on=S;
end
}):dep(i);
x:color({flag=T.."_marker_color",default=t,cb=function(S)p.col=S;
end
});
local S=x:settings();
S:slider({name="size",flag=T.."_marker_size",min=4,max=24,default=14,suffix="px",cb=function(t)p.size=t;
end
});
S:slider({name="fade",flag=T.."_marker_fade",min=0.1,max=5,dec=1,default=1,suffix="s",cb=function(t)p.fade=t;
end
});
S=O:toggle({name="sound",flag=T.."_sound",cb=function(t)A.on=t;
if t then
    K.spawn(b.prepare,G,false);
end;
end
}):dep(i);
S:dropdown({flag=T.."_sound_value",values=o.list,default=Y,cb=function(o)A.name=o;
K.spawn(b.prepare,G,false);
end
});
S:settings():slider({name="volume",flag=T.."_sound_volume",min=0.1,max=5,dec=1,default=1,cb=function(K)A.vol=K;
b.prepare(G,false);
end
});
end;
m("hit",1,"mc bow");
m("kill",2,"skeet");
local function m(b,K,S)local o,t,G="skins."..K,h.sel[K].t;
b:dropdown({name="model",flag=o..".model",values=h.models(K),cb=function(i)h.set(K,"model",i);
if not(G)then
    return;
end;
local Y=h.cards(K,i,t.wear);
i=Y[1]and Y[1].value or nil;
for O=1,#Y,1 do
    if Y[O].value==t.skin then
        i=t.skin;
        break;
    end;
end;
G:setvalues(Y,true);
G:set(i);
end
});
if S then
    b:slider({name="wear",flag=o..".wear",min=0,max=100,suffix="%",cb=function(S)h.set(K,"wear",S/100);
    if G then
        G:setvalues(h.cards(K,t.model,t.wear),true);
    end;
end
});
end;
G=b:cards({flag=o..".skin",cols=3,values=h.cards(K,"Stock",0),default="Stock",cb=function(b)h.set(K,"skin",b);
end
});
end;
m(j.tabs.skins:section({name="knives"}),"knife",true);
m(j.tabs.skins:section({name="gloves",side=2}),"glove");
return true;
end;
D.aC=function()local m,j,h,b,K=D.load("e"),D.load("ai"),D.load("al"),D.load("am"),Color3.new(1,1,1);
local S,o,t=j.order,h.refresh,m.tabs.aim;
j=t:profile({id="aim",items=h.names,global="global"});
j.cb=o;
h.ui=j;
j=t:page({name="main",cols=3});
h,t,m=j:section({name="silent aim"}),j:section({name="accuracy",side=2}),j:section({name="weapon",side=3});
j=h:toggle({name="enable",flag="legit.on",cb=o});
h:toggle({name="team check",flag="legit.team",default=true,cb=o}):dep(j);
h:toggle({name="auto shoot",flag="legit.auto",cb=o}):dep(j);
dtFastTg=h:toggle({name="double tap",flag="legit.dt",default=true,cb=o}):dep(j):settings():toggle({name="fast second shot",flag="legit.dt_fast",cb=function(v) getgenv()._bs_dt_fast=v==true; saveExtra(); end});
h:toggle({name="rapid fire",flag="legit.rapid",default=true,cb=o}):dep(j);
h:slider({name="rapid power",flag="legit.rapidmult",min=1,max=12,default=5,cb=o}):dep(j);
h:toggle({name="auto revolver",flag="legit.autorev",cb=o}):dep(j):settings():toggle({name="auto switch",flag="legit.autoswitch",cb=o});
b.bind(h:dropdown({name="target",multi=true,values=b.values,cb=b.set}):dep(j));
h:dropdown({name="hitboxes",flag="legit.hb",multi=true,values=S,default={"head","chest"},cb=o}):dep(j);
h:dropdown({name="prefer",flag="legit.prefer",values=S,default="head",cb=o}):dep(j);
h:slider({name="fov",flag="legit.fov",min=0,max=180,default=8,suffix="\194\176",cb=o}):dep(j);
S=h:toggle({name="draw fov",flag="legit.dfov",cb=o}):dep(j);
S:color({flag="legit.dfov_col",default=K,cb=o});
h=S:settings();
h:toggle({name="gradient",flag="legit.dfov_grad",cb=o}):color({flag="legit.dfov_col2",default=K,cb=o});
h:toggle({name="fill",flag="legit.dfov_fill",cb=o}):color({flag="legit.dfov_fcol",default=K,cb=o});
h:toggle({name="fill gradient",flag="legit.dfov_fgrad",cb=o}):color({flag="legit.dfov_fcol2",default=K,cb=o});
t:slider({name="min damage",flag="legit.mindmg",min=0,max=150,cb=o}):dep(j);
t:toggle({name="auto wall",flag="legit.aw",cb=o}):dep(j):settings():slider({name="min damage",flag="legit.awmindmg",min=0,max=150,cb=o});
h=t:toggle({name="multipoints",flag="legit.multipoint",cb=o}):dep(j):settings();
h:slider({name="head",flag="legit.headsize",min=0,max=100,default=65,suffix="%",cb=o});
h:slider({name="chest",flag="legit.chestsize",min=0,max=100,default=60,suffix="%",cb=o});
h:slider({name="stomach",flag="legit.stomachsize",min=0,max=100,default=60,suffix="%",cb=o});
h:slider({name="arms",flag="legit.armssize",min=0,max=100,default=55,suffix="%",cb=o});
h:slider({name="legs",flag="legit.legssize",min=0,max=100,default=55,suffix="%",cb=o});
t:toggle({name="auto scope",flag="legit.autoscope",cb=o}):dep(j);
t:slider({name="force origin",flag="legit.originshift",min=0,max=8,dec=1,zero="off",suffix="st",cb=o}):dep(j);
m:toggle({name="no recoil",flag="legit.norecoil",cb=o});
m:toggle({name="no spread",flag="legit.nospread",cb=o});
m:toggle({name="insta reload",flag="legit.instantreload",cb=o});
b.refresh();
return true;
end;
D.aD=function()local m,j,h,b,K=D.load("e"),D.load("ai"),D.load("al"),D.load("at"),Color3.new(1,1,1);
local S,o,t=j.order,b.refresh,m.tabs.trigger;
m=t:profile({id="trigger",items=h.names,global="global"});
m.cb=o;
b.ui=m;
m,b=t:section({name="trigger bot"}),t:section({name="accuracy",side=2});
h=m:toggle({name="enable",flag="trig.on",cb=o});
m:toggle({name="team check",flag="trig.team",default=true,cb=o}):dep(h);
m:toggle({name="auto revolver",flag="trig.autorev",cb=o}):dep(h):settings():toggle({name="auto switch",flag="trig.autoswitch",cb=o});
m:dropdown({name="hitboxes",flag="trig.hb",multi=true,values=S,default={"head","chest","stomach","arms"},cb=o}):dep(h);
m:dropdown({name="prefer",flag="trig.prefer",values=S,default="head",cb=o}):dep(h);
t=m:toggle({name="draw fov",flag="trig.dfov",cb=o}):dep(h);
t:color({flag="trig.dfov_col",default=K,cb=o});
j=t:settings();
j:toggle({name="gradient",flag="trig.dfov_grad",cb=o}):color({flag="trig.dfov_col2",default=K,cb=o});
j:toggle({name="fill",flag="trig.dfov_fill",cb=o}):color({flag="trig.dfov_fcol",default=K,cb=o});
j:toggle({name="fill gradient",flag="trig.dfov_fgrad",cb=o}):color({flag="trig.dfov_fcol2",default=K,cb=o});
b:slider({name="min damage",flag="trig.mindmg",min=0,max=150,cb=o}):dep(h);
b:slider({name="hit chance",flag="trig.hc",min=1,max=100,default=70,suffix="%",cb=o}):dep(h);
b:toggle({name="auto wall",flag="trig.aw",cb=o}):dep(h):settings():slider({name="min damage",flag="trig.awmindmg",min=0,max=150,cb=o});
return true;
end;
D.aE=function()local m,j=D.load("b"),D.load("a");
local h,b=D.load("e"),m.lp;
local K=m.players;
local S=m.workspace;
local m=h.lib;
local h=string.lower;
local o=math.max;
local t,G,i=math.floor,{},false;
local function Y(O,T)local x=O:GetAttribute("LastKiller")==b.Name;
if x~=(T:GetAttribute("LastKiller")==b.Name)then
    return x;
end;
return h(O.DisplayName.."\0"..O.Name)<h(T.DisplayName.."\0"..T.Name);
end;
local function h()local O,T={},o(0,t(tonumber(b:GetAttribute("Spectators"))or 0));
if T==0 then
    return O;
end;
local o,t=b:GetAttribute("Team"),S:GetAttribute("ServerGamemode")=="Competitive";
for S,S in K:GetPlayers()do
    if S~=b then
        if S.Parent==K then
            if S:GetAttribute("IsSpectating")==true then
                if t then
                    if o then
                        if o=="Spectators"then O[#O+1]=S;
                    elseif  S:GetAttribute("Team")==o then
                        O[#O+1]=S;
                    end;
                else
                    O[#O+1]=S;
                end;
            else
                O[#O+1]=S;
            end;
        end;
    end;
end;
end;
table.sort(O,Y);
for S=#O,T+1,-1 do
    O[S]=nil;
end;
return O;
end;
local function S()if i then
    return;
elseif  not(j.alive())then
    return;
end;
i=true;
task.defer(function()i=false;
if j.alive()then
    pcall(m.spectators,m,h());
end;
end);
end;
local function m(h)if h==b then
    return;
elseif  G[h]then
    return;
end;
G[h]=h:GetAttributeChangedSignal("IsSpectating"):Connect(S);
end;
for h,h in K:GetPlayers()do
    m(h);
end;
j.connect(b:GetAttributeChangedSignal("Spectators"),S);
j.connect(K.PlayerAdded,function(h)m(h);
S();
end);
j.connect(K.PlayerRemoving,function(m)local h=G[m];
if h then
    h:Disconnect();
    G[m]=nil;
end;
S();
end);
j.teardown(function()for m,j in G,nil,nil do
    j:Disconnect();
    G[m]=nil;
end;
end);
S();
return true;
end;
local m=D.load("a");
m.takeover();
local j=D.load("b").reclaim;
local h,b=D.load("e"),D.load("p");
local K=D.load("G");
local S=D.load("I");
local o=D.load("J");
local t=D.load("K");
local G=D.load("N");
local i=D.load("H");
local Y=D.load("P");
local O=D.load("v");
D.load("Q");
local T=D.load("R");
local x=D.load("S");
D.load("W");
local p=D.load("X");
local A=D.load("_");
local M=D.load("aa");
local a,B=D.load("af"),D.load("ac");
local N=D.load("aq");
local I=D.load("as");
local R=D.load("ap");
local n=D.load("av");
local E=D.load("aw");
D.load("ax");
j();
D.load("az");
D.load("aA");
D.load("aB");
D.load("aC");
D.load("aD");
D.load("aE");
local function d(w)pcall(w);
j();
end;
local function j()d(p.sync);
d(o.sync);
d(i.step);
d(A.step);
d(N.auto);
end;
local function i()d(b.step);
d(R.step);
d(n.step);
d(B.step);
d(o.step_fx);
d(t.step);
d(T.step);
d(G.step);
d(Y.step);
d(I.step);
d(E.step);
end;
local function b()d(S.sync);
d(O.pump);
d(x.step);
d(M.step);
end;
local S,o={beat=j,early=i,late=b},loadstring("local s = ...\10local rs = game:GetService(\"RunService\")\10local a = \"\\0\" .. tostring(math.random(1e7, 9e7))\10local b = \"\\0\" .. tostring(math.random(1e7, 9e7))\10s.hb = rs.Heartbeat:Connect(s.beat)\10rs:BindToRenderStep(a, Enum.RenderPriority.Camera.Value + 3, s.early)\10rs:BindToRenderStep(b, Enum.RenderPriority.Last.Value + 1, s.late)\10s.stop = function()\10\9rs:UnbindFromRenderStep(a)\10\9rs:UnbindFromRenderStep(b)\10end\10","=bs_world");
if o and pcall(o,S)then
    m.adopt(S.hb);
    if type(S.stop)=="function"then m.teardown(S.stop);
end;
else
    m.connect(D.load("b").run.Heartbeat,j);
    m.bind(Enum.RenderPriority.Camera.Value+3,i);
    m.bind(Enum.RenderPriority.Last.Value+1,b);
end;
Y.attach(a.from_packet);
a.start();
K.Load();
m.teardown(function()if K._loaded then
    pcall(K.Unload);
end;
end);

h.finish();
m.publish(m.release);

pcall(function()
    local rs = game:GetService("RunService")
    local Players = game:GetService("Players")
    local g = getgenv()
    local lp = Players.LocalPlayer
    g._bs_aspect = g._bs_aspect == true
    g._bs_aspect_scale = tonumber(g._bs_aspect_scale) or 1
    g._bs_cam_fov = g._bs_cam_fov == true
    g._bs_cam_fov_val = tonumber(g._bs_cam_fov_val) or 90
    g._bs_hat = g._bs_hat == true
    if typeof(g._bs_hat_col) ~= "Color3" then
        g._bs_hat_col = Color3.fromRGB(120, 200, 255)
    end
    g._bs_hat_transp = tonumber(g._bs_hat_transp) or 0.15
    g._bs_hat_size = tonumber(g._bs_hat_size) or 1.4
    g._bs_hat_height = tonumber(g._bs_hat_height) or 1.15
    if g._bs_hat_trail == nil then g._bs_hat_trail = true end
    if typeof(g._bs_hat_trail_col) ~= "Color3" then
        g._bs_hat_trail_col = Color3.fromRGB(255, 120, 200)
    end
    local chinahatInst, chinahatTrailObj
    local function clearChinahat()
        if chinahatInst then pcall(function() chinahatInst:Destroy() end) end
        chinahatInst, chinahatTrailObj = nil, nil
        g._bs_hat_inst, g._bs_hat_trail_obj = nil, nil
    end
    local function applyChinahat()
        clearChinahat()
        if not g._bs_hat then return end
        local char = lp.Character
        local head = char and char:FindFirstChild("Head")
        if not head then return end
        local hat = Instance.new("Part")
        hat.Name = "ZamlChinahat"
        hat.Anchored = false
        hat.CanCollide = false
        hat.CanQuery = false
        hat.CanTouch = false
        hat.CastShadow = false
        hat.Material = Enum.Material.Neon
        hat.Color = g._bs_hat_col
        hat.Transparency = g._bs_hat_transp or 0.15
        hat.Size = Vector3.new(0.05, 0.05, 0.05)
        hat.Massless = true
        hat.Parent = char
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://1033714"
        local hs = g._bs_hat_size or 1.4
        local hh = g._bs_hat_height or 1.15
        mesh.Scale = Vector3.new(hs, hs * 0.55, hs)
        mesh.Offset = Vector3.new(0, hh * 0.35, 0)
        mesh.Parent = hat
        local weld = Instance.new("Weld")
        weld.Part0 = head
        weld.Part1 = hat
        weld.C0 = CFrame.new(0, hh * 0.5, 0)
        weld.Parent = hat
        chinahatInst = hat
        g._bs_hat_inst = hat
        if g._bs_hat_trail then
            local a0 = Instance.new("Attachment")
            a0.Position = Vector3.new(0, 0.1, 0)
            a0.Parent = hat
            local a1 = Instance.new("Attachment")
            a1.Position = Vector3.new(0, -0.35, 0)
            a1.Parent = hat
            local tr = Instance.new("Trail")
            tr.Attachment0 = a0
            tr.Attachment1 = a1
            tr.Color = ColorSequence.new(g._bs_hat_trail_col)
            tr.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 1),
            })
            tr.Lifetime = 0.55
            tr.MinLength = 0.08
            tr.FaceCamera = true
            tr.LightEmission = 0.7
            tr.WidthScale = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            })
            tr.Parent = hat
            chinahatTrailObj = tr
            g._bs_hat_trail_obj = tr
        end
    end
    g._bs_hat_apply = applyChinahat
    lp.CharacterAdded:Connect(function()
        task.defer(function()
            task.wait(0.5)
            applyChinahat()
        end)
    end)
    task.defer(applyChinahat)
    rs:BindToRenderStep("BS_AspectFOV", Enum.RenderPriority.Camera.Value + 2, function()
        local cam = workspace.CurrentCamera
        if not cam then return end
        if g._bs_cam_fov then
            cam.FieldOfView = g._bs_cam_fov_val or 90
        end
        if g._bs_aspect then
            local s = math.clamp(tonumber(g._bs_aspect_scale) or 1, 0.5, 1.5)
            if math.abs(s - 1) > 0.01 then
                local cf = cam.CFrame
                local p, r, u, b = cf.Position, cf.RightVector, cf.UpVector / s, -cf.LookVector
                cam.CFrame = CFrame.new(p.X, p.Y, p.Z, r.X, u.X, b.X, r.Y, u.Y, b.Y, r.Z, u.Z, b.Z)
            end
        end
    end)
end)

pcall(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")
    local Debris = game:GetService("Debris")
    local lp = Players.LocalPlayer
    local g = getgenv()

    local function guiParent()
        local ok, h = pcall(function()
            if gethui then return gethui() end
        end)
        if ok and h then return h end
        return game:GetService("CoreGui")
    end

    local function col(c, fallback)
        if typeof(c) == "Color3" then return c end
        return fallback
    end

    -- foot trails: real Trail welded to both feet (zaml stamps do not show)
    local footJunk = {}
    local function clearFeet()
        for i = 1, #footJunk do
            pcall(function() footJunk[i]:Destroy() end)
        end
        table.clear(footJunk)
    end
    local function findLimb(char, names)
        for i = 1, #names do
            local p = char:FindFirstChild(names[i])
            if p and p:IsA("BasePart") then return p end
        end
        return nil
    end
    local function applyFeet()
        clearFeet()
        if not g._bs_feet then return end
        local char = lp.Character
        if not char then return end
        local limbs = {
            findLimb(char, {"LeftFoot", "Left Leg", "LeftLowerLeg"}),
            findLimb(char, {"RightFoot", "Right Leg", "RightLowerLeg"}),
        }
        local c = col(g._bs_feet_col, Color3.fromRGB(140, 210, 255))
        local life = math.clamp(tonumber(g._bs_feet_life) or 0.45, 0.2, 1.5)
        for i = 1, 2 do
            local foot = limbs[i]
            if foot then
                local y = -foot.Size.Y * 0.45
                local a0 = Instance.new("Attachment")
                a0.Name = "BSFootA0"
                a0.Position = Vector3.new(-0.18, y, 0)
                a0.Parent = foot
                local a1 = Instance.new("Attachment")
                a1.Name = "BSFootA1"
                a1.Position = Vector3.new(0.18, y, 0)
                a1.Parent = foot
                local tr = Instance.new("Trail")
                tr.Name = "BSFootTrail"
                tr.Attachment0 = a0
                tr.Attachment1 = a1
                tr.Color = ColorSequence.new(c)
                tr.Lifetime = life
                tr.MinLength = 0.05
                tr.FaceCamera = true
                tr.LightEmission = 0.75
                tr.WidthScale = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                })
                tr.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.15),
                    NumberSequenceKeypoint.new(1, 1),
                })
                tr.Parent = foot
                footJunk[#footJunk + 1] = a0
                footJunk[#footJunk + 1] = a1
                footJunk[#footJunk + 1] = tr
            end
        end
    end

    -- jump circle, flat on the ground
    local jumpWasAir, jumpCd = false, 0
    local jumpRay = RaycastParams.new()
    jumpRay.FilterType = Enum.RaycastFilterType.Exclude
    local fxFolder = Instance.new("Folder")
    fxFolder.Name = "BSExtraFX"
    fxFolder.Parent = workspace
    local function spawnJumpCircle(pos)
        local base = math.clamp(tonumber(g._bs_jc_size) or 7, 2, 24)
        local c = col(g._bs_jc_col, Color3.fromRGB(180, 220, 255))
        for i = 1, 3 do
            local ring = Instance.new("Part")
            ring.Name = "BSJumpCircle"
            ring.Anchored = true
            ring.CanCollide = false
            ring.CanQuery = false
            ring.CanTouch = false
            ring.CastShadow = false
            ring.Material = Enum.Material.Neon
            ring.Color = c
            ring.Transparency = 0.1
            ring.Shape = Enum.PartType.Cylinder
            local start = base * 0.35
            ring.Size = Vector3.new(0.08, start, start)
            ring.CFrame = CFrame.new(pos + Vector3.new(0, 0.04 * i, 0)) * CFrame.Angles(0, 0, math.rad(90))
            ring.Parent = fxFolder
            local scale = base + i * 2.2
            TweenService:Create(ring, TweenInfo.new(0.45 + i * 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(0.04, scale, scale),
                Transparency = 1,
            }):Play()
            Debris:AddItem(ring, 0.9)
        end
    end

    -- emotes (local animation, may not play on a custom rig)
    local EMOTES = {
        wave = "rbxassetid://507770239",
        point = "rbxassetid://507770453",
        cheer = "rbxassetid://507770677",
        laugh = "rbxassetid://507770818",
        dance = "rbxassetid://507771019",
        dance2 = "rbxassetid://507776043",
        dance3 = "rbxassetid://507777268",
    }
    local emoteTrack, emoteAnim
    local function stopEmote()
        if emoteTrack then pcall(function() emoteTrack:Stop() emoteTrack:Destroy() end) end
        if emoteAnim then pcall(function() emoteAnim:Destroy() end) end
        emoteTrack, emoteAnim = nil, nil
    end
    local function applyEmote()
        stopEmote()
        if not g._bs_emote then return end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local id = EMOTES[tostring(g._bs_emote_name or "wave")] or EMOTES.wave
        local anim = Instance.new("Animation")
        anim.AnimationId = id
        emoteAnim = anim
        local ok, track = pcall(function() return hum:LoadAnimation(anim) end)
        if ok and track then
            track.Looped = true
            track.Priority = Enum.AnimationPriority.Action
            pcall(function() track:Play(0.15) end)
            emoteTrack = track
        end
    end

    -- local custom model, other players still see the normal body
    local modelState = { visual = nil, hidden = {} }
    local function clearModel()
        if modelState.visual then pcall(function() modelState.visual:Destroy() end) end
        modelState.visual = nil
        for part, tr in pairs(modelState.hidden) do
            pcall(function()
                if part and part.Parent and part:IsA("BasePart") then
                    part.LocalTransparencyModifier = tr
                end
            end)
        end
        table.clear(modelState.hidden)
    end
    local function hideBody(char)
        for _, bp in ipairs(char:GetDescendants()) do
            if bp:IsA("BasePart") and bp.Name ~= "HumanoidRootPart" then
                modelState.hidden[bp] = bp.LocalTransparencyModifier
                bp.LocalTransparencyModifier = 1
            end
        end
    end
    local function weldPart(model, hrp, name, size, off, color, mat)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.Anchored = false
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Massless = true
        p.CastShadow = false
        p.Material = mat or Enum.Material.SmoothPlastic
        p.Color = color
        p.CFrame = hrp.CFrame * CFrame.new(off)
        p.Parent = model
        local w = Instance.new("WeldConstraint")
        w.Part0 = hrp
        w.Part1 = p
        w.Parent = p
    end
    local function applyModel()
        clearModel()
        local name = tostring(g._bs_model_name or "enderman")
        if not g._bs_model or name == "off" then return end
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (char and hrp) then return end
        local model = Instance.new("Model")
        model.Name = "BSCustomModel"
        local hip = (hum and hum.HipHeight) or 2
        if name == "block" then
            weldPart(model, hrp, "Body", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), Color3.fromRGB(255, 120, 190), Enum.Material.Neon)
            weldPart(model, hrp, "Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 1.8, 0), Color3.fromRGB(255, 180, 220), Enum.Material.Neon)
        else
            local black = Color3.fromRGB(10, 10, 14)
            local eye = Color3.fromRGB(180, 40, 255)
            local legH, bodyH, armH, headH = 2.4, 2.6, 2.8, 0.95
            local legW, bodyW, armW, headW = 0.45, 0.85, 0.35, 0.75
            weldPart(model, hrp, "LLeg", Vector3.new(legW, legH, legW), Vector3.new(-0.28, -hip + legH * 0.5 - 0.1, 0), black)
            weldPart(model, hrp, "RLeg", Vector3.new(legW, legH, legW), Vector3.new(0.28, -hip + legH * 0.5 - 0.1, 0), black)
            local bodyY = -hip + legH + bodyH * 0.5 - 0.05
            weldPart(model, hrp, "Torso", Vector3.new(bodyW, bodyH, 0.45), Vector3.new(0, bodyY, 0), black)
            local armY = bodyY + bodyH * 0.15
            weldPart(model, hrp, "LArm", Vector3.new(armW, armH, armW), Vector3.new(-(bodyW * 0.5 + armW * 0.55), armY - armH * 0.25, 0), black)
            weldPart(model, hrp, "RArm", Vector3.new(armW, armH, armW), Vector3.new(bodyW * 0.5 + armW * 0.55, armY - armH * 0.25, 0), black)
            local headY = -hip + legH + bodyH + headH * 0.5 - 0.05
            weldPart(model, hrp, "Head", Vector3.new(headW, headH, headW * 0.85), Vector3.new(0, headY, 0), black)
            weldPart(model, hrp, "LEye", Vector3.new(0.18, 0.12, 0.08), Vector3.new(-0.18, headY + 0.1, -headW * 0.42), eye, Enum.Material.Neon)
            weldPart(model, hrp, "REye", Vector3.new(0.18, 0.12, 0.08), Vector3.new(0.18, headY + 0.1, -headW * 0.42), eye, Enum.Material.Neon)
        end
        hideBody(char)
        model.Parent = char
        modelState.visual = model
    end

    -- weapon crosshair: scope for awp, hipfire for other guns
    local xgui = Instance.new("ScreenGui")
    xgui.Name = "BSWeaponXhair"
    xgui.ResetOnSpawn = false
    xgui.IgnoreGuiInset = true
    xgui.DisplayOrder = 1000
    pcall(function() xgui.Parent = guiParent() end)
    local lines = {}
    for i = 1, 4 do
        local f = Instance.new("Frame")
        f.Name = "L" .. i
        f.BorderSizePixel = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Visible = false
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.Parent = xgui
        local grad = Instance.new("UIGradient")
        grad.Rotation = i <= 2 and 0 or 90
        grad.Parent = f
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.new(0, 0, 0)
        stroke.Thickness = 1
        stroke.Enabled = false
        stroke.Parent = f
        lines[i] = f
    end
    local dot = Instance.new("Frame")
    dot.Name = "Dot"
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromScale(0.5, 0.5)
    dot.BorderSizePixel = 0
    dot.Visible = false
    dot.Parent = xgui
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    local circle = Instance.new("Frame")
    circle.Name = "Circle"
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.fromScale(0.5, 0.5)
    circle.BackgroundTransparency = 1
    circle.BorderSizePixel = 0
    circle.Visible = false
    circle.Parent = xgui
    local circleCorner = Instance.new("UICorner")
    circleCorner.CornerRadius = UDim.new(1, 0)
    circleCorner.Parent = circle
    local circleStroke = Instance.new("UIStroke")
    circleStroke.Thickness = 1.5
    circleStroke.Parent = circle

    local solidSeq = NumberSequence.new(0)
    local gradA = NumberSequence.new(1, 0)
    local gradB = NumberSequence.new(0, 1)
    local hiddenGui = {}
    local function restoreHidden()
        for inst, vis in pairs(hiddenGui) do
            pcall(function()
                if inst and inst.Parent then inst.Visible = vis end
            end)
        end
        table.clear(hiddenGui)
    end
    local function hideReticle(root, scoped)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            local hide = false
            if d:IsA("Frame") and (d.Name == "Left" or d.Name == "Right" or d.Name == "Top" or d.Name == "Bottom") then
                hide = true
            elseif d:IsA("ImageLabel") then
                local s = d.AbsoluteSize
                if scoped then
                    hide = s.X < 420 and s.Y < 420
                else
                    hide = d.Name == "Crosshair" or d.Name == "Center" or (s.X < 80 and s.Y < 80)
                end
            end
            if hide and hiddenGui[d] == nil and d:IsDescendantOf(xgui) == false then
                hiddenGui[d] = d.Visible
                d.Visible = false
            end
        end
    end
    local function weaponName()
        local char = lp.Character
        if not char then return nil end
        local raw = char:GetAttribute("CurrentEquipped")
        if type(raw) == "string" and raw ~= "" then
            if string.sub(raw, 1, 1) == "{" then
                local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
                if ok and type(data) == "table" and type(data.Name) == "string" then
                    return data.Name
                end
            else
                return raw
            end
        end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then return tool.Name end
        return nil
    end
    local function isKnife(name)
        if not name then return true end
        local n = string.lower(name)
        return n:find("knife") or n:find("grenade") or n == "c4" or n:find("molotov") or n:find("incendiary") or n:find("flash") or n:find("smoke") or n:find("decoy") or n:find("zeus") or n:find("taser")
    end
    local PISTOLS = { ["desert eagle"]=true, deagle=true, ["usp-s"]=true, usp=true, ["glock-18"]=true, glock=true, p250=true, ["five-seven"]=true, ["tec-9"]=true, ["dual berettas"]=true, ["r8 revolver"]=true, revolver=true, ["cz75-auto"]=true, p2000=true }
    local SMGS = { ["mac-10"]=true, mp9=true, mp7=true, ["ump-45"]=true, ["pp-bizon"]=true, p90=true, mp5=true }
    local function autoHip(name)
        local n = string.lower(name or "")
        if PISTOLS[n] then return "Dot" end
        if SMGS[n] then return "T" end
        if n:find("awp") or n:find("ssg") or n:find("scar") or n:find("g3sg") then return "Dot" end
        return "Cross"
    end
    local function scopeRoot()
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        if not pg then return nil end
        for _, name in ipairs({ "SniperScope", "ScopeGui", "Scope" }) do
            local gobj = pg:FindFirstChild(name, true)
            if gobj and gobj:IsA("GuiObject") then return gobj end
        end
        return nil
    end
    local function paintLines(style, lengthPct, gap, thick, color, outline)
        local len = math.clamp(tonumber(lengthPct) or 60, 10, 100) / 100
        gap = tonumber(gap) or 12
        thick = tonumber(thick) or 1
        style = style or "Line"
        local isGrad = style == "Gradient"
        local isMountain = style == "Mountain"
        local isCS = style == "CS"
        local isDot = style == "Dot"
        local isCircle = style == "Circle"
        local isT = style == "T"
        local useGap = (style == "Cross" or style == "Gradient" or style == "CS" or style == "T" or style == "Mountain") and gap or 0
        dot.Visible = false
        circle.Visible = false
        for i = 1, 4 do
            local f = lines[i]
            local grad = f:FindFirstChildOfClass("UIGradient")
            local stroke = f:FindFirstChildOfClass("UIStroke")
            f.BackgroundColor3 = color
            f.BackgroundTransparency = 0
            f.Visible = true
            f.Rotation = 0
            if grad then
                grad.Transparency = isGrad and ((i % 2 == 1) and gradA or gradB) or solidSeq
            end
            if stroke then stroke.Enabled = outline == true end
            if isDot or isCircle then
                f.Visible = false
            elseif isMountain then
                if i == 1 then
                    f.AnchorPoint = Vector2.new(1, 0.5)
                    f.Position = UDim2.new(0.5, -useGap, 0.5, 8)
                    f.Size = UDim2.new(0.22 * len, 0, 0, thick)
                    f.Rotation = -28
                elseif i == 2 then
                    f.AnchorPoint = Vector2.new(0, 0.5)
                    f.Position = UDim2.new(0.5, useGap, 0.5, 8)
                    f.Size = UDim2.new(0.22 * len, 0, 0, thick)
                    f.Rotation = 28
                elseif i == 3 then
                    f.AnchorPoint = Vector2.new(0.5, 1)
                    f.Position = UDim2.new(0.5, 0, 0.5, -useGap)
                    f.Size = UDim2.new(0, thick, 0.28 * len, 0)
                else
                    f.Visible = false
                end
            elseif isT then
                if i == 1 then
                    f.AnchorPoint = Vector2.new(1, 0.5)
                    f.Position = UDim2.new(0.5, -useGap, 0.5, 0)
                    f.Size = UDim2.new(0.5 * len, 0, 0, thick)
                elseif i == 2 then
                    f.AnchorPoint = Vector2.new(0, 0.5)
                    f.Position = UDim2.new(0.5, useGap, 0.5, 0)
                    f.Size = UDim2.new(0.5 * len, 0, 0, thick)
                elseif i == 3 then
                    f.AnchorPoint = Vector2.new(0.5, 1)
                    f.Position = UDim2.new(0.5, 0, 0.5, -useGap)
                    f.Size = UDim2.new(0, thick, 0.5 * len, 0)
                else
                    f.Visible = false
                end
            else
                local gp = (style == "Cross" or isCS or isGrad) and useGap or 0
                local th = isCS and math.max(1, thick - 0.5) or thick
                if i == 1 then
                    f.AnchorPoint = Vector2.new(1, 0.5)
                    f.Position = UDim2.new(0.5, -gp, 0.5, 0)
                    f.Size = UDim2.new(0.5 * len, 0, 0, th)
                elseif i == 2 then
                    f.AnchorPoint = Vector2.new(0, 0.5)
                    f.Position = UDim2.new(0.5, gp, 0.5, 0)
                    f.Size = UDim2.new(0.5 * len, 0, 0, th)
                elseif i == 3 then
                    f.AnchorPoint = Vector2.new(0.5, 1)
                    f.Position = UDim2.new(0.5, 0, 0.5, -gp)
                    f.Size = UDim2.new(0, th, 0.5 * len, 0)
                else
                    f.AnchorPoint = Vector2.new(0.5, 0)
                    f.Position = UDim2.new(0.5, 0, 0.5, gp)
                    f.Size = UDim2.new(0, th, 0.5 * len, 0)
                end
            end
        end
        if isDot then
            dot.Visible = true
            dot.BackgroundColor3 = color
            dot.Size = UDim2.fromOffset(4, 4)
        elseif isCircle then
            circle.Visible = true
            circle.Size = UDim2.fromOffset(18, 18)
            circleStroke.Color = color
        end
    end
    local function hideLines()
        for i = 1, 4 do lines[i].Visible = false end
        dot.Visible = false
        circle.Visible = false
    end

    -- lag peek: tiny side shift, camera angle stays, snap back on release
    local KEYS = {
        LeftAlt = Enum.KeyCode.LeftAlt,
        Q = Enum.KeyCode.Q,
        E = Enum.KeyCode.E,
        C = Enum.KeyCode.C,
        V = Enum.KeyCode.V,
        X = Enum.KeyCode.X,
    }
    local peeking, peekSaved = false, nil
    local function peekKey()
        return KEYS[tostring(g._bs_peek_key or "LeftAlt")] or Enum.KeyCode.LeftAlt
    end
    local function stopPeek()
        if not peeking then return end
        peeking = false
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if hrp and peekSaved then
            hrp.CFrame = peekSaved
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
        peekSaved = nil
    end
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if not g._bs_peek then return end
        if input.KeyCode ~= peekKey() then return end
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 or peeking then return end
        peekSaved = hrp.CFrame
        peeking = true
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == peekKey() then stopPeek() end
    end)

    g._bs_extras_apply = function(kind)
        if kind == "feet" or kind == "all" then applyFeet() end
        if kind == "emote" or kind == "all" then applyEmote() end
        if kind == "model" or kind == "all" then applyModel() end
        if kind == "peek" and not g._bs_peek then stopPeek() end
    end

    lp.CharacterAdded:Connect(function()
        task.defer(function()
            task.wait(0.45)
            applyFeet()
            applyEmote()
            applyModel()
        end)
    end)
    task.defer(function()
        applyFeet()
        applyEmote()
        applyModel()
    end)

    RunService.RenderStepped:Connect(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if g._bs_jc and hrp and hum and hum.Health > 0 then
            jumpRay.FilterDescendantsInstances = { char, fxFolder }
            local hip = hum.HipHeight or 2
            local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -(hip + 2.8), 0), jumpRay)
            local onGround = hit ~= nil
            local vy = hrp.AssemblyLinearVelocity.Y
            local state = hum:GetState()
            if (not onGround and vy < -2) or state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
                jumpWasAir = true
            end
            if jumpWasAir and onGround and vy > -4 then
                local now = os.clock()
                if now - jumpCd >= 0.28 then
                    jumpCd = now
                    jumpWasAir = false
                    spawnJumpCircle(hit.Position + Vector3.new(0, 0.05, 0))
                end
            end
        end

        if peeking and peekSaved and hrp then
            local cam = workspace.CurrentCamera
            local right = cam and cam.CFrame.RightVector or hrp.CFrame.RightVector
            right = Vector3.new(right.X, 0, right.Z)
            if right.Magnitude > 0.01 then
                right = right.Unit
                local dist = math.clamp(tonumber(g._bs_peek_dist) or 3, 1, 5)
                local side = g._bs_peek_left and -1 or 1
                hrp.CFrame = peekSaved + right * dist * side
                hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
            end
        end

        local scopedGui = scopeRoot()
        local scoped = (scopedGui and scopedGui.Visible == true) or (char and char:GetAttribute("IsSniperScoped") == true)
        local gun = weaponName()
        local showScope = g._bs_scope_xhair and scoped
        local showHip = g._bs_gun_xhair and (not scoped) and gun and not isKnife(gun)
        if not showScope and not showHip then
            hideLines()
            if next(hiddenGui) then restoreHidden() end
            return
        end
        local style, color3
        if showScope then
            style = tostring(g._bs_scope_style or "CS")
            color3 = col(g._bs_scope_col, Color3.new(1, 1, 1))
            hideReticle(scopedGui, true)
        else
            style = tostring(g._bs_hip_style or "Auto")
            if style == "Auto" then style = autoHip(gun) end
            color3 = col(g._bs_hip_col, Color3.fromRGB(0, 255, 140))
            local pg = lp:FindFirstChildOfClass("PlayerGui")
            local main = pg and pg:FindFirstChild("MainGui")
            local mid = main and main:FindFirstChild("Gameplay") and main.Gameplay:FindFirstChild("Middle")
            hideReticle(mid, false)
        end
        paintLines(style, g._bs_xhair_len or 60, g._bs_xhair_gap or 8, g._bs_xhair_thick or 1, color3, showHip)
    end)
end)

return true;


