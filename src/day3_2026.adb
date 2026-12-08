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
      Square_Length : Positive;

      Side         : Positive := 1;

      Current_Row : Ada.Strings.Unbounded.Unbounded_String;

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
            end if;
         end loop;

      end loop;

      Ada.Text_IO.Put_Line("Square_Count " & Square_Count'Img);

      Ada.Text_IO.Close(Input_File);

   end run;

end Day3_2026;
