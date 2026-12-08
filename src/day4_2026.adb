with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
use Ada.Strings.Unbounded;
with Ada.Text_IO;

package body Day4_2026 is

--     --- Day 4: Perilous Pier ---
--  The ever-growing train slowly rolls to a stop near an array of shipping containers at the top secret North Pole port. Although these containers surely hold many useful things, the Elves are specifically looking for a shipment of parabolas.
--
--  The shipping containers are normally well-organized, but things have fallen into mild disarray due to the recent weather. Even the barcodes on the shipping containers have been too damaged to read clearly!
--
--  You'll need to repair the shipping container barcodes before you can track down the parabolas. You go to make a list of all of the existing barcodes, but one of the Elves seems to have anticipated this situation and has already put together the list (your puzzle input) for you.
--
--  Each line of text in the list represents a single barcode. Barcodes consist of an ordered list of any of six colors: red (r), orange (o), yellow (y), green (g), blue (b), and violet (v).
--
--  However, none of the barcodes are in good condition, and parts of the barcodes can't be read at all; whenever a color can't be determined, a question mark (?) is given instead.
--
--  For example:
--
--  rgbrgbrgbr
--  ?rv
--  o??v???y
--  ??bg?v??
--  ??b?????
--  ???
--  Because of the damage, all of the barcodes need to be reprinted. There is a barcode printer available, but it costs money to use due to a licensing agreement nobody can quite remember.
--
--  Strangely, the barcode printer charges money per instruction and not based on the length of the barcode being printed. Each instruction consists of a single color, and once you push "print", it will repeat that list of instructions until it has produced a barcode of the desired length. (Once a barcode is printed, the printer's memory is cleared automatically, so you can't reuse instructions between barcodes.)
--
--  So, to produce the barcode rgbrgbrgbr, you could provide the printer with the instructions rgbrgbrgbr, but that would be more expensive than necessary. Instead, you'll need to give it the shortest sequence of instructions possible. If you provide the printer with merely rgb, then it will repeat that sequence until the correct length is reached, producing exactly the desired output of rgbrgbrgbr (the final gb or any future rgbs are cut off automatically). So, the fewest instructions you could give the barcode printer to produce rgbrgbrgbr is 3.
--
--  The next barcode, ?rv, contains an illegible color. These colors probably weren't important anyway, so you can have the barcode printer produce any color you like in those positions. So, while instructions like orv would cause the barcode to produce output matching the two known colors in the correct positions, you can be more efficient; the instructions vr would cost only 2 and produce the barcode vrv (cutting off the next rvrvrvr...), matching all of the known colors in the barcode you're trying to replace.
--
--  The barcode o??v???y requires a minimum of five instructions to reproduce, such as ovyvo. These instructions would cause the barcode printer to produce ovyvoovy.
--
--  The barcode ??bg?v?? requires a minimum of four instructions; one way to do this is with bvbg, producing bvbgbvbg.
--
--  The barcode ??b????? requires a minimum of one instruction, b, which produces bbbbbbbb.
--
--  The fully-illegible barcode ??? can be replaced by sending the printer any instructions, so the minimum number of required instructions is one (like, for example, r, which would produce rrr).
--
--  So, in this example, the total number of instructions required to produce every barcode is 16 (3 + 2 + 5 + 4 + 1 + 1).
--
--  Figure out the fewest number of instructions required to reprint each barcode in the list. What is the total number of required instructions?

   function Get_Input (S : in Ada.Text_IO.File_Type) return Ada.Strings.Unbounded.Unbounded_String
   is

      USV : constant Ada.Strings.Unbounded.Unbounded_String :=
        Ada.Strings.Unbounded.Text_IO.Get_Line (S);

   begin

      return USV;

   end Get_Input;

   Procedure Find_Shortest (Input : in      Ada.Strings.Unbounded.Unbounded_String;
                            Shortest :  out Long_Long_Integer)
   is

      Character_Under_Test : Character;
      Character_For_Comparison : Character;

      Test_Index : Integer := 1;

      Valid : Boolean;

   begin

      --  need to break the string down into substrings
      --  starting at length 1 running to the full length of the string
      Outer_Loop:
      for X in 1 .. Ada.Strings.Unbounded.Length (Input)
      loop

         --  assume this substring is the one, until proven otherwise
         Valid := True;
         Shortest := Long_Long_Integer(X);

         --  now scan for repeating occurrances of the substring
         --  checking each character in the main string offset by the substring length
         Inner_Loop:
         for Y in 1 .. X
         loop

            Character_Under_Test := Ada.Strings.Unbounded.Element (Source => Input,
                                                                   Index  => Y);

            -- strictly speaking we could start at the second substring as we know
            -- the first substring must be an exact match, as it's the substring we
            -- are matching in the first place
            Test_Index := Y;

            --  ensure we don't go over the full length
            --  as the instructions say that the string might
            --  not be an exact multiple of the substring
            --  but that's fine
            while Test_Index <= Ada.Strings.Unbounded.Length (Input)
            loop
               Character_For_Comparison :=
                 Ada.Strings.Unbounded.Element (Source => Input,
                                                Index  => Test_Index);

               --  are we looking for a '? in the substring
               --  if so change it to the first current one we are comparing against
               --  that way the first non-'?' becomes the one that has to match
               --  any preceeding that must be '? so they don't matter
               if Character_Under_Test = '?'
               then
                  Character_Under_Test := Character_For_Comparison;
                  --  we have a match, so just carry on
               elsif Character_For_Comparison = Character_Under_Test
               then
                  null;
                  --  we have failed the match, and we aren't checking a wildcard '?'
                  --  so we can't have a valid substring in this case
                  --  so abandon and increase the length of the substring and
                  --  start again
               elsif Character_For_Comparison /= '?' and then
                 Character_Under_Test /= Character_For_Comparison
               then
                  Valid    := False;
                  Shortest := 0;
                  exit Inner_Loop;
               end if;

               --  advance to the next character for checking
               Test_Index := Test_Index + X;
            end loop;

         end loop Inner_Loop;

         exit Outer_Loop when Valid;

      end loop Outer_Loop;

   end Find_Shortest;

   procedure run is

      Input_File   : Ada.Text_IO.File_Type;

      Current_Line : Ada.Strings.Unbounded.Unbounded_String;

      Total_Instructions : Long_Long_Integer := 0;
      Current_Instructions : Long_Long_Integer := 0;

   begin

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day4_2026.txt");

      while not Ada.Text_IO.End_Of_File (Input_File) loop

         Current_Line := Get_Input (Input_File);

         Find_Shortest (Input    => Current_Line,
                        Shortest => Current_Instructions);

         Total_Instructions := @ + Current_Instructions;

      end loop;

      Ada.Text_IO.Put_Line ("Total_Instructions " & Total_Instructions'Image);

      Ada.Text_IO.Close (Input_File);

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day4_2026.txt");

      Total_Instructions := 0;

      --  assuming the current algorithm will still work if we append all
      --  the strings together and it isn't too big that it will take days
      while not Ada.Text_IO.End_Of_File (Input_File) loop

         Current_Line := @ & Get_Input (Input_File);

      end loop;

      Find_Shortest (Input    => Current_Line,
                     Shortest => Current_Instructions);

      Total_Instructions := @ + Current_Instructions;

      Ada.Text_IO.Put_Line ("Total_Instructions II " & Total_Instructions'Image);

      Ada.Text_IO.Close(Input_File);

   end run;

end Day4_2026;
