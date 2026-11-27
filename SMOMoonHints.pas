program SMOMoonHints;

uses
    crt,sysutils;

type
    Tmoon = record
        id : word;
        kingdom : string;
        name : string;
    end;

var
    moon : array [0..835] of Tmoon;
    f : file of Tmoon;
    buffer : Tmoon; // set to size of one record for blockread and blockwrite
    Rcount : word;
    i : word;
    s : string;
    key : char;
    tf : textfile;

const
    fname = 'allmoons.txt';
    finput = 'allmoons.lst';

function FindKingdom (var num : word) : string;
var
    x : byte = 17; // we start with the largest number
    kd : array [0..16] of word =
        (30,70,159,201,277,286,321,402,457,528,596,606,668,706,810,834,835); // number of moons in each kingdom
    kdname : array [0..16] of string =
        ('Cap Kingdom','Cascade Kingdom','Sand Kingdom','Lake Kingdom','Wooded Kingdom','Cloud Kingdom',
         'Lost Kingdom','Metro Kingdom','Snow Kingdom','Seaside Kingdom','Luncheon Kingdom','Ruined Kingdom',
         'Bowser''s Kingdom','Moon Kingdom','Mushroom Kingdom','Dark Side','Darker Side');
begin
    repeat
        x := x - 1;
        if num <= kd[x] then
            FindKingdom := kdname[x];
    until (num > kd[x]) or (x = 0);
end;

procedure FindMoon;
begin
    repeat
        write ('Enter moon ID (1-836): ');
        readln (i);
        if (i = 0) or (i > 836) then
            writeln ('Incorrect moon ID. Try again...');
    until (i > 0) and (i < 837);
    i := i - 1;
    writeln;
    assign (f,fname);
    reset (f);
    seek (f,i);
    blockread (f,buffer,1,Rcount);
    close (f);
    writeln (buffer.id+1:3,'  ',buffer.kingdom,'  ',buffer.name);
    write ('Press enter to continue...');
    readln;
end;

procedure RandomMoon;
begin
    assign (f,fname);
    reset (f);
    randomize;
    seek (f,random(835));
    blockread (f,buffer,1,Rcount);
    close (f);
    writeln (buffer.id+1:3,'  ',buffer.kingdom,'  ',buffer.name);
    write ('Press enter to continue...');
    readln;
end;

procedure CreateDB;
begin
    assign (f,fname);
    if FileExists(fname) = true then // check if file already exists
        begin
            write ('File already exists! Press enter to return to main menu...');
            readln;
        end
    else
        begin
            rewrite (f);
            close (f);
        end;
end;

procedure EditDB;
begin
    assign (f,fname);
    if FileExists(fname) = true then // check if file already exists
        reset (f)
    else
        rewrite (f);
    writeln;
    repeat
        repeat
            write ('Enter moon ID (1-836): ');
            readln (i);
            if i > 836 then
                writeln ('Incorrect moon ID. Try again...');
        until i < 837;
        i := i - 1;
        write ('Enter moon name:      ');
        readln (s);
        seek (f,i);
        moon[i].id := i;
        moon[i].kingdom := FindKingdom(i);
        moon[i].name := s;
        write (f,moon[i]);
        write ('Add another moon?       [y/n]');
        readln (key);
    until key = 'n';
    close (f);
end;

procedure ImportDB;
begin
    assign (f,fname);
    reset (f);
    assign (tf,finput);
    reset (tf);
    i := 0;
    while not eof(tf) do
        begin
            readln (tf,s);
            buffer.id := i;
            buffer.kingdom := FindKingdom(i);
            buffer.name := s;
            blockwrite (f,buffer,1,Rcount);
            i := i + 1;
        end;
    close (f);
    close (tf);
end;

procedure PrintDB;
begin
    assign (f,fname);
    reset (f);
    writeln;
    writeln ('List of moons:');
    writeln;
    i := 0;
    while not eof(f) do
        begin
            blockread (f,buffer,1,Rcount);
            writeln (buffer.id+1:3,'  ',buffer.kingdom,'  ',buffer.name);
            i := i + 1;
            if (i mod 20 = 0) then
                begin
                    writeln;
                    write ('Press enter to continue...');
                    readln;
                    writeln;
                end;
            if (i = 836) then
                begin
                    writeln; writeln; writeln;
                    writeln; writeln;
                    write ('Press enter to continue...');
                    readln;
                end;
        end;
    close (f);
end;

begin
    repeat
        clrscr;
        writeln ('* * * * * * * * * * * * * * * * * * * * * * * * * *');
        writeln ('*  _____                    _____         _       *');
        writeln ('* |   __|_ _ ___ ___ ___   |     |___ ___|_|___   *');
        writeln ('* |__   | | | . | -_|  _|  | | | | .''|  _| | . |  *');
        writeln ('* |_____|___|  _|___|_|    |_|_|_|__,|_| |_|___|  *');
        writeln ('*      _____|_|_                        ___       *');
        writeln ('*     |     |_| |_ _ ___ ___ ___ _ _   | | |      *');
        writeln ('*     |  |  | . | | |_ -|_ -| -_| | |  |_  |      *');
        writeln ('*     |_____|___|_  |___|___|___|_  |    |_|      *');
        writeln ('*               |___|           |___|             *');
        writeln ('*                                                 *');
        writeln ('* * * * * * * * * * * * * * * * * * * * * * * * * *');
        writeln;
        writeln ('What would you like to do?');
        writeln;
        writeln ('Find a moon            [f]');
        writeln ('Pick a random moon     [r]');
        writeln ('Create database        [c]');
        writeln ('Edit database          [e]');
        writeln ('Import database        [i]');
        writeln ('Print database         [p]');
        writeln ('Exit                   [x]');
        readln (key);
        case key of
            'f' : FindMoon;
            'r' : RandomMoon;
            'c' : CreateDB;
            'e' : EditDB;   
            'i' : ImportDB;
            'p' : PrintDB;
            'x' : exit;
        end;
    until key = 'x';
    writeln;
end.
