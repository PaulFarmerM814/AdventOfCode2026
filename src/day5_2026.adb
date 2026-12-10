with Ada.Strings.Fixed;
with Ada.Strings.Maps;
with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;
with Ada.Long_Long_Integer_Text_IO;

with Ada.Containers.Doubly_Linked_Lists;

package body Day5_2026 is

--     --- Day 5: Rhythmic Factory ---
--  You leave the mountains of shipping containers and turn the corner to arrive at some kind of large manufacturing facility. Although the facility produces a vast assortment of useful components, what you're here for today is multiple large tanks of magic smoke.
--
--  The Elves don't need any help loading the magic smoke onto the train, so you spend a few minutes exploring the interesting machines in the facility. In one room, a group of Elves is struggling to operate what appears to be a normal microwave.
--
--  As you approach, you discover that the Elves are just trying to figure out how to input the appropriate cook time for their lunch. Once you're close enough to read the button labels, you immediately realize the problem: this isn't actually a normal microwave at all. It's a fancy microwave.
--
--  Fancy microwaves are similar to normal microwaves. They have a screen which can display digits, and they have buttons that let you input the cook time. However, one important difference is that fancy microwaves have unusual buttons (for optimized product experience ergonomics, apparently).
--
--  The screen initially displays the value 0. The available buttons (your puzzle input) might be any of the following, where A and B are placeholders for numbers:
--
--  [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would change the value to 3, and pushing it a second time would change the value to 33.
--  [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0, pushing [*11] once would leave the value as 0; if the screen currently shows 123, pushing [*11] would change the value to 1353.
--  [/A]: When pressed, divides the displayed value by A, rounded down. If the screen currently shows 118, pushing [/7] would change the value to 16; pushing [/7] again would change the value to 2.
--  [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows 0, pushing [0->8] would change the value to 8.
--  [oct]: When pressed, replaces the displayed value with the digits of its octal representation. If the screen currently shows 123, pushing [oct] would change the value to 173; pushing [oct] a second time would change the value to 255.
--  [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.
--  Rather than call you every time they want to cook something in the microwave, the Elves would like to know every number that they can reach with at most three button presses (starting from the screen displaying 0).
--
--  For example, suppose the fancy microwave had these buttons:
--
--  [9] [*9] [/2] [1->9] [oct] [bksp]
--  Starting from 0, you could obtain the following numbers with at most three button presses (where each number is followed by an example method to obtain it):
--
--  0: (no buttons pushed)
--  1: [9][oct][bksp]
--  2: [9][/2][/2]
--  4: [9][/2]
--  5: [9][oct][/2]
--  8: [9][*9][bksp]
--  9: [9]
--  11: [9][oct]
--  13: [9][oct][oct]
--  36: [9][/2][*9]
--  40: [9][*9][/2]
--  49: [9][9][/2]
--  81: [9][*9]
--  89: [9][*9][1->9]
--  99: [9][9]
--  119: [9][oct][9]
--  121: [9][*9][oct]
--  143: [9][9][oct]
--  729: [9][*9][*9]
--  819: [9][*9][9]
--  891: [9][9][*9]
--  999: [9][9][9]
--  The sum of all of these numbers (counting each distinct number only once) is 4268.
--
--  Considering just the buttons on the Elves' fancy microwave, what is the sum of every number reachable in at most three button presses?

   Max_Level : Integer := 3;

   Number_Count : Long_Long_Integer := 0;

   type Parameter_Type is (Parameter1,
                           Parameter2);

   type Instruction_Type is (None,
                             Multiply,
                             Divide,
                             Backspace,
                             Octal,
                             Replace_X,
                             Add_Number);

   type Instruction_Record (Instruction : Instruction_Type) is
      record
         case Instruction is
            when Multiply =>
               Multiply_By  : Long_Long_Integer;
            when Divide =>
               Divide_By    : Long_Long_Integer;
            when Backspace =>
               null;
            when Octal =>
               null;
            when Replace_X =>
               Replace_What : Character;
               Replace_With : Character;
            when Add_Number =>
               New_Number   : Long_Long_Integer;
            when None =>
               null;
         end case;
      end record;

   type Instruction_Record_Ptr is access all Instruction_Record;

   function Equals (Left, Right : in Instruction_Record_Ptr) return Boolean;

   package Instruction_List is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Instruction_Record_Ptr,
                                                                       "="          => Equals);

   Instruction_Set : Instruction_List.List;

   Used_Array : array (Long_Long_Integer range 0..9999) of Boolean := (others => False);

   function Equals (Left, Right : in Instruction_Record_Ptr) return Boolean
   is
   begin
      return Left = Right;
   end Equals;

   procedure Get_Input (S : Ada.Text_IO.File_Type)
   is

      USV : Ada.Strings.Unbounded.Unbounded_String;

      Parameter_1 : Ada.Strings.Unbounded.Unbounded_String;
      Parameter_2 : Ada.Strings.Unbounded.Unbounded_String;

      Current_Element : Character;

      Instruction_Set_Ptr : Instruction_Record_Ptr;

      Current_Parameter : Parameter_Type;

      Current_Instruction : Instruction_Type;

   begin

      while not Ada.Text_IO.End_Of_File (S) loop

         USV := Ada.Strings.Unbounded.Text_IO.Get_Line (S);

         for X in 1 .. Ada.Strings.Unbounded.Length (USV)
         loop
            Current_Element := Ada.Strings.Unbounded.Element (Source => USV,
                                                              Index  => X);
            case Current_Element
            is
               when '[' =>
                  Parameter_1 := Ada.Strings.Unbounded.Null_Unbounded_String;
                  Parameter_2 := Ada.Strings.Unbounded.Null_Unbounded_String;

                  Current_Parameter := Parameter1;

                  Current_Instruction := None;

               when ']' =>
                  case Current_Instruction is
                     when None =>
                        null;
                     when Multiply =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction => Multiply,
                                                  Multiply_By => Long_Long_Integer'Value
                                                    (Ada.Strings.Unbounded.To_String (Parameter_1)));
                     when Divide =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction => Divide,
                                                  Divide_By   => Long_Long_Integer'Value
                                                    (Ada.Strings.Unbounded.To_String (Parameter_1)));
                     when Octal =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction => Octal);
                     when Backspace =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction => Backspace);
                     when Replace_X =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction  => Replace_X,
                                                  Replace_What => Ada.Strings.Unbounded.Element (Source => Parameter_1,
                                                                                                 Index  => 1),
                                                  Replace_With => Ada.Strings.Unbounded.Element (Source => Parameter_2,
                                                                                                 Index  => 1));
                     when Add_Number =>
                        Instruction_Set_Ptr :=
                          new Instruction_Record'(Instruction => Add_Number,
                                                  New_Number  => Long_Long_Integer'Value(Ada.Strings.Unbounded.To_String(Parameter_1)));

                  end case;
                  Instruction_Set.Append (New_Item => Instruction_Set_Ptr);
               when '*' =>
                  Current_Instruction := Multiply;
               when '/' =>
                  Current_Instruction := Divide;
               when 'o' =>
                  Current_Instruction := Octal;
               when 'b' =>
                  Current_Instruction := Backspace;
               when '-' =>
                  Current_Instruction := Replace_X;
               when '>' =>
                  if Current_Instruction = Replace_X
                  then
                     Current_Parameter := Parameter2;
                  else
                     Current_Instruction := None;
                  end if;
               when '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
                  if Current_Instruction = None
                  then
                     Current_Instruction := Add_Number;
                  end if;

                  if Current_Parameter = Parameter1
                  then
                     Ada.Strings.Unbounded.Append (Parameter_1, Current_Element);
                  else
                     Ada.Strings.Unbounded.Append (Parameter_2, Current_Element);
                  end if;
               when others =>
                  null;
            end case;


         end loop;

      end loop;

   end Get_Input;

   procedure Single_Instruction (Instruction_String       : in out Ada.Strings.Unbounded.Unbounded_String;
                                 Instruction_String_Value : in out Long_Long_Integer;
                                 Instruction              : in Instruction_Record_Ptr)
   is
      Octal_String : String (1 .. 20);

      Map          : Ada.Strings.Maps.Character_Mapping;

      Temp_Instruction_String       : Ada.Strings.Unbounded.Unbounded_String;
      Temp_Instruction_String_Value : Long_Long_Integer;

   begin

      case Instruction.Instruction
      is
      --  in all cases of string 'image, Ada will add a leading space, so remove that before
      --  putting back into the string value
         when Multiply =>
            Temp_Instruction_String_Value := Instruction_String_Value * Instruction.Multiply_By;

            --  trap for exceeding 4 digits, this doesn't matter for Part I
            if Temp_Instruction_String_Value < 10_000
            then
               Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String
                 (Temp_Instruction_String_Value'Image (2 .. Temp_Instruction_String_Value'Image'Last));
               Instruction_String_Value := Temp_Instruction_String_Value;
            end if;

         when Divide =>
            --  Ada divide already rounds down, so we are safe with this
            Instruction_String_Value := Instruction_String_Value / Instruction.Divide_By;
            Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String
              (Instruction_String_Value'Image (2 .. Instruction_String_Value'Image'Last));

         when Backspace =>
            --  only one digit, so replace with 0 explicitly
            if Instruction_String_Value < 10
            then
               Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String ("0");
               Instruction_String_Value := 0;
            else
               Instruction_String_Value := @ / 10;
               Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String
                 (Instruction_String_Value'Image (2 .. Instruction_String_Value'Image'Last));
            end if;

         when Octal =>
            --  convert to Octal, but also check if the result > 4 digits as it won't fit on the screen for Part II
            --  the conversion result is '8#<num>#' (i.e. length 7 for 4 digits)
            Octal_String := (others          => ' ');
            Ada.Long_Long_Integer_Text_IO.Put (To   => Octal_String,
                                               Item => Long_Long_Integer'Value (Ada.Strings.Unbounded.To_String (Instruction_String)),
                                               Base => 8);
            Temp_Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String (Ada.Strings.Fixed.Trim (Source => Octal_String,
                                                                                                          Side   => Ada.Strings.Both));
            if Ada.Strings.Unbounded.Length (Source => Temp_Instruction_String) <= 7
            then
               Instruction_String := Ada.Strings.Unbounded.Unbounded_Slice (Source => Temp_Instruction_String,
                                                                            Low    => 3,
                                                                            High   => Ada.Strings.Unbounded.Length (Temp_Instruction_String) - 1);
               Instruction_String_Value := Long_Long_Integer'Value(Ada.Strings.Unbounded.To_String(Instruction_String));
            end if;

         when Replace_X =>
            Map := Ada.Strings.Maps.To_Mapping (From => "" & Instruction.Replace_What, To => "" & Instruction.Replace_With);
            Instruction_String := Ada.Strings.Unbounded.Translate (Source  => Instruction_String,
                                                                   Mapping => Map);
            Instruction_String_Value := Long_Long_Integer'Value (Ada.Strings.Unbounded.To_String (Instruction_String));


         when Add_Number =>
            --  only add if we only have 3 digits at the moment
            if Instruction_String_Value < 1_000
            then
               if Instruction_String_Value = 0
               then
                  Instruction_String_Value := Instruction.New_Number;
               else
                  Instruction_String_Value := Instruction_String_Value * 10 + Instruction.New_Number;
               end if;

               Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String
                 (Instruction_String_Value'Image (2 .. Instruction_String_Value'Image'Last));

            end if;
         when None =>
            null;
      end case;

   end Single_Instruction;

   procedure Single_Set (Instruction_String_Start       : in out Ada.Strings.Unbounded.Unbounded_String;
                         Instruction_String_Start_Value : in Long_Long_Integer;
                         Level                          : in Integer)
   is
      use type Ada.Containers.Count_Type;

      Cursor       : Instruction_List.Cursor;

      Instruction  : Instruction_Record_Ptr;

      Instruction_String : Ada.Strings.Unbounded.Unbounded_String;
      Instruction_String_Value : Long_Long_Integer;

      Result : Long_Long_Integer;

   begin

      Cursor := Instruction_List.First (Container => Instruction_Set);
      for X in 1 .. Instruction_List.Length (Instruction_Set)
      loop
         Instruction_String := Instruction_String_Start;
         Instruction_String_Value := Instruction_String_Start_Value;
         Instruction := Instruction_List.Element (Position => Cursor);

         if X /= Instruction_List.Length (Instruction_Set)
         then
            Instruction_List.Next (Position => Cursor);
         end if;

         Single_Instruction (Instruction_String, Instruction_String_Value, Instruction);

         Result := Instruction_String_Value;

         if not Used_Array (Result)
         then
            Used_Array (Result) := True;

            --  Ada.Text_Io.Put_Line ("instruction " & Instruction.Instruction'Image);
            --  Ada.Text_Io.Put_Line ("result " & Result'Img);

            Number_Count := @ + Result;

            --  infinite levels for Part II until we can't get any more answers
            --  but if we have already processed a value, don't get caught trying
            --  to repeat something we've already repeated
            --  as factorial length will take for ever
            if Level = -1
            then
               Single_Set (Instruction_String_Start       => Instruction_String,
                           Instruction_String_Start_Value => Instruction_String_Value,
                           Level                          => -1);
            end if;

         end if;

         --  Part I - just go for 3 levels (i.e. 3 keypresses)
         if Level /= Max_Level and then level /= -1
         then
            Single_Set (Instruction_String_Start       => Instruction_String,
                        Instruction_String_Start_Value => Instruction_String_Value,
                        Level                          => Level + 1);
         end if;

      end loop;

   end Single_Set;

   procedure Run is

      Input_File   : Ada.Text_IO.File_Type;

      Instruction_String : Ada.Strings.Unbounded.Unbounded_String;
      Instruction_String_Value : Long_Long_Integer;

   begin
      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day5_2026.txt");

      Get_Input (Input_File);

      --  keep a string and an integer version of the
      --  screen - can do an easy Octal conversion using Text_Io
      --  and also use string manipulation for the 'replace'
      Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String ("0");
      Instruction_String_Value := 0;

      Single_Set (Instruction_String_Start       => Instruction_String,
                  Instruction_String_Start_Value => Instruction_String_Value,
                  Level                          => 1);

      Ada.Text_Io.Put_Line ("Number_Count Part I " & Number_Count'Img);

      --  Part II - infinite levels
      Number_Count := 0;
      Max_Level := -1;

      Used_Array := (others => False);

      Instruction_String := Ada.Strings.Unbounded.To_Unbounded_String ("0");
      Instruction_String_Value := 0;

      Single_Set (Instruction_String_Start       => Instruction_String,
                  Instruction_String_Start_Value => Instruction_String_Value,
                  Level                          => -1);

      Ada.Text_Io.Put_Line ("Number_Count Part II " & Number_Count'Img);

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day5_2026;
