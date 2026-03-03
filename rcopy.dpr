program rcopy;

{$APPTYPE CONSOLE}

uses
  Windows, Classes, SysUtils;

procedure abort(s:string);
begin
  writeln(s);
  halt(1);
end;

const

  defaultBufSize = 512;

var
  inf,outf:TFileStream;
  buf:Pointer;
  bufsize:integer;
  progr:string;
  start:integer;
  left:integer;
begin
  writeln('Recovery Copy v1.02 - Copyright (c) 2002 SSG <ssg@sourtimes.org>'#13#10);
  if ParamCount < 2 then abort('Usage: RCOPY sourcefile destfile [startoffset]');

  write('processing...');
  SetErrorMode(SEM_FAILCRITICALERRORS);
  try
    inf := TFileStream.Create(ParamStr(1),fmOpenRead);
  except
    abort('input open error');
    exit;
  end;

  try
    outf := TFileStream.Create(ParamStr(2),fmOpenWrite);
  except
    try
      outf := TFileStream.Create(paramStr(2),fmCreate);
    except
      abort('output create error');
      exit;
    end;
  end;

  if ParamCount < 3 then start := 0 else start := StrToIntDef(ParamStr(3),0);

  GetMem(buf,defaultBufSize);
  inf.Position := start;
  outf.Position := start;

  while inf.Position < inf.Size do begin
    progr := IntToStr(inf.Position*100 div inf.Size)+'%';
    write(progr+StringOfChar(#8,length(progr)));
    bufsize := defaultBufSize;
    left := inf.Size-inf.Position;
    if bufsize > left then bufsize := left;
    try
      inf.Read(buf^,bufsize);
    except
      writeln(IntToStr(bufsize)+' bytes skipped (error)');
      inf.Seek(bufsize,soFromCurrent);
      FillChar(buf^,bufsize,0);
    end;
    try
      outf.Write(buf^,bufsize);
    except
      abort('write error!?');
    end;
  end;

  writeln('done!');
end.
