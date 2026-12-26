with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with Ada.Containers.Vectors;

package body Day3_2026 is

   Package Forest_Vector_Type is new Ada.Containers.Vectors (Index_Type   => Positive,
                                                          Element_Type => Ada.Strings.Unbounded.Unbounded_String,
                                                          "="          => Ada.Strings.Unbounded."=");

   Forest : Forest_Vector_Type.Vector;

   function Get_Input (S : in Ada.Text_IO.File_Type) return Ada.Strings.Unbounded.Unbounded_String
   is

      USV : constant Ada.Strings.Unbounded.Unbounded_String :=
        Ada.Strings.Unbounded.Text_IO.Get_Line (S);

   begin

      return USV;

   end Get_Input;

   procedure run is

      use type Forest_Vector_Type.Vector;

      Input_File   : Ada.Text_IO.File_Type;

      Square_Count : Natural := 0;
      Rotated_Square_Count : Natural := 0;
      Square_Length : Positive;

      Current_Row : Ada.Strings.Unbounded.Unbounded_String;

      Offset_Row : Ada.Strings.Unbounded.Unbounded_String;
      Offset_1 : Natural := 0;
      Offset_2 : Natural := 0;

   begin

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day3_2026.txt");

      while not Ada.Text_IO.End_Of_File (Input_File) loop

         declare

            current_string : constant Ada.Strings.Unbounded.Unbounded_String := Get_Input (Input_File);

         begin

            Forest := @ & Current_String;

         end;

      end loop;

      for Y in Integer range 1 .. Integer(Forest.Length)-1
      loop

         Current_Row := Forest.Element (Index => Y);

         for X in 1 .. Ada.Strings.Unbounded.Length(Current_Row) - 1
         loop
            if Ada.Strings.Unbounded.Element (Current_Row, X) = '#'
            then
               for X1 in X + 1 .. Ada.Strings.Unbounded.Length (Current_Row)
               loop
                  if Ada.Strings.Unbounded.Element (Current_Row, X1) = '#'
                  then
                     Square_Length := X1 - X;
                     if Y + Square_Length <= Integer(Forest.Length)
                     then
                        if Ada.Strings.Unbounded.Element (Forest.Element (Index => Y + Square_Length), X) = '#'
                          and then
                            Ada.Strings.Unbounded.Element (Forest.Element (Index => Y + Square_Length), X1) = '#'
                        then
                           Square_Count := @ + 1;
                        end if;
                     end if;
                  end if;
               end loop;

               --  Part II - we already check for non-rotated squares in Part I,
               --            so just do the rotated here
               --            nothing complicated, just check from the current '#' down and along
               --            for all the remaining rows
               --            if we encounter a '#', treat this as 1 side, and work out the coordinates
               --            of the other 2 '#' which will always be based on the x and y offsets
               --            of the first side point found (using x or y as appropriate in the other corners)
               for Y1 in Integer range Y + 1 .. Integer (Forest.Length)
               loop
                  Offset_Row := Forest.Element (Index => Y1);
                  for X1 in X + 1 .. Ada.Strings.Unbounded.Length (Offset_Row)
                  loop
                     Offset_1 := X1 - X;
                     Offset_2 := Y1 - Y;
                     if Ada.Strings.Unbounded.Element (Offset_Row, X1) = '#'
                     then
                        if Y1 + Offset_1 <= Integer (Forest.Length)
                          and then
                            X1 - Offset_2 >= 1
                        then
                           if Ada.Strings.Unbounded.Element (Forest.Element (Index => Y1 + Offset_1), X1 - Offset_2) = '#'
                           then
                              if Y + Offset_1 <= Integer (Forest.Length)
                                and then
                                  X - Offset_2 >= 1
                              then
                                 if Ada.Strings.Unbounded.Element (Forest.Element (Index => Y + Offset_1), X - Offset_2) = '#'
                                 then
                                    Rotated_Square_Count := @ + 1;
                                 end if;
                              end if;
                           end if;
                        end if;
                     end if;
                  end loop;
               end loop;

            end if;
         end loop;

      end loop;

      Ada.Text_IO.Put_Line("Square_Count " & Square_Count'Img);
      Ada.Text_IO.Put_Line("Rotated_Square_Count " & Rotated_Square_Count'Img);
      Ada.Text_IO.Put_Line("Sum " & Natural'Image(Rotated_Square_Count + Square_Count) );

      Ada.Text_IO.Close(Input_File);

   end run;

end Day3_2026;
