with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with GNAT.String_Split;

with Ada.Containers.Doubly_Linked_Lists;

package body Day11_2026 is
--  --- Day 11: Sprawling Warehouse ---
--  The Elves bring the train to a stop at a massive storage facility that seems to go on forever. Due to its proximity to the North Pole complex, a vast array of useful things have been staged here. Today, the Elves just need to grab the official North Pole hard copy of pi.
--
--  You all make your way inside and find the on-duty warehouse manager. He explains that the bad weather recently caused a nearby tree to fall and take out the power lines for the facility. Although they managed to repair the power lines, the brief power outage had given one of the Elves an opportunity to take a walk, during which she found a particularly cool rock. When she brought the rock back, another Elf got a little too excited about it, startling yet another Elf across the warehouse, who spilled his coffee on the only computer old enough to run the warehouse logistics software that tracks where items are located.
--
--  They do have a backup copy of the warehouse logistics software (your puzzle input), but no computer to run it on. Fortunately, he does remember that the official North Pole hard copy of pi is item number 2026. You should be able to feed that item number into the software to get the location of pi.
--
--  The logistics software runs on a computer that has only a single register called the accumulator, or acc for short. The software is written in a simple but unusual assembly language which only has two instructions:
--
--  acc = acc + X takes the current value of the accumulator, adds X to it, and stores the result back into the accumulator.
--  acc = X - acc takes the value X, subtracts the value of the accumulator from it, and stores the result into the accumulator.
--  So, if the accumulator contains 11, the instruction acc = acc + -3 would change the accumulator to 8. After that, the instruction acc = 93 - acc would change the accumulator to 85.
--
--  Optionally, any instruction can be modified by a single conditional expression which appears after the instruction. This condition can be in one of two forms:
--
--  ... if acc < Y means the instruction is only run if the accumulator's value is less than Y.
--  ... if acc > Y means the instruction is only run if the accumulator's value is greater than Y.
--  So, if the accumulator starts with the value 90, running the instruction acc = acc + 10 if acc < 100 would change the accumulator to 100. If the same instruction were run a second time, it would do nothing, leaving 100 in the accumulator.
--
--  For example, suppose you had the following logistics software:
--
--  acc = acc + 48 if acc < 460
--  acc = 1538 - acc
--  acc = 2109 - acc if acc > 1055
--  acc = acc + 513
--  acc = acc + -8 if acc > 1554
--  acc = 3937 - acc
--  acc = 4773 - acc if acc > 2385
--  acc = acc + 1 if acc > 2380
--  acc = 4765 - acc if acc < 2382
--  acc = acc + -1 if acc < 2384
--  acc = 4769 - acc if acc < 2385
--  acc = acc + -359
--  To run the program, initialize the accumulator to the item number of the item you would like to locate, 2026. Then, execute each instruction from top to bottom. Afterward, the accumulator will contain the ID of the location where that item is stored.
--
--  In the above example, running the logistics software on item number 2026 produces a location ID of 3545.
--
--  What location ID does the logistics software report for item number 2026?

   --     --- Part Two ---
   --  You and the other Elves head over to the location you identified. However, instead of finding the official North Pole hard copy of pi, you only find a book titled "Warehouse Logistics Software Operation Manual".
   --
   --  According to the manual, someone misremembered what the logistics software actually does. Rather than taking an item number and returning its location ID, the logistics software actually takes a location ID and returns the item number of the item stored there.
   --
   --  Location IDs are integers, but are otherwise unconstrained; they can even be negative! The Elves need the complete hard copy of pi and can't afford to miss any pieces, so you need to figure out every location ID which produces the item number of the hard copy, 2026.
   --
   --  In the above example, there are exactly 40 location IDs which produce item number 2026:
   --
   --  412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447,
   --  448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477,
   --  478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507
   --  How many location IDs produce item number 2026?

   NEG_INF : constant Long_Long_Integer := -10 ** 18;
   POS_INF : constant Long_Long_Integer := 10 ** 18;

   type Hi_Lo_Type is
      record
         Lo : Long_Long_Integer;
         Hi : Long_Long_Integer;
      end record;

   package Interval_List is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Hi_Lo_Type,
                                                                    "="          => "=");


   function "<" (Left, Right : Hi_Lo_Type) return Boolean is
   begin
      if Left.Lo /= Right.Lo then
         return Left.Lo < Right.Lo;
      end if;
      return Left.Hi < Right.Hi;
   end "<";

   package Interval_Sorting is new Interval_List.Generic_Sorting;

   type Acc_Check_Type_Type is
     (None,
      LT,
      GT);

   type Instruction_Type is
      record
         Acc_Multplier      : Long_Long_Integer;
         Acc_Check          : Long_Long_Integer;
         Acc_Check_Type     : Acc_Check_Type_Type;
         Numeral            : Long_Long_Integer;
      end record;

   type Instruction_Access_Type is access all Instruction_Type;

   function "=" (A, B : in Instruction_Access_Type) return Boolean;

   package Instruction_List is new Ada.Containers.Doubly_Linked_Lists (Element_Type => Instruction_Access_Type,
                                                                       "="          => "=");

   function "=" (A, B : in Instruction_Access_Type) return Boolean
   is
   begin
      return A.all = B.all;
   end "=";

   Input_Instruction_List : Instruction_List.List;

   procedure Get_Input (S : Ada.Text_IO.File_Type)
   is

      use type GNAT.String_Split.Slice_Number;

      USV : constant Ada.Strings.Unbounded.Unbounded_String := Ada.Strings.Unbounded.Text_IO.Get_Line (S);

      Split_String : GNAT.String_Split.Slice_Set;

      Current_Instruction : Instruction_Type;

      Separator    : constant Natural := Ada.Strings.Unbounded.Index (USV, "=");

      New_Instruction : Instruction_Access_Type;

   begin

      Gnat.String_Split.Create (S          => Split_String,
                                From       => Ada.Strings.Unbounded.Slice (Source => USV,
                                                                           Low    => Separator + 2,
                                                                           High   => Ada.Strings.Unbounded.Length (USV)),
                                Separators => " ",
                                Mode       => Gnat.String_Split.Multiple);

      if (GNAT.String_Split.Slice (S     => Split_String,
                                   Index => 1) = "acc")
      then
         Current_Instruction.Acc_Multplier := 1;
         Current_Instruction.Numeral := Long_Long_Integer'Value (GNAT.String_Split.Slice (S     => Split_String,
                                                                                          Index => 3));
      else
         Current_Instruction.Acc_Multplier := -1;
         Current_Instruction.Numeral := Long_Long_Integer'Value (GNAT.String_Split.Slice (S     => Split_String,                                                                                          Index => 1));
      end if;

      if GNAT.String_Split.Slice_Count (S => Split_String) = 7
      then
         if GNAT.String_Split.Slice (S     => Split_String,
                                     Index => 6) = ">"
         then
            Current_Instruction.Acc_Check_Type := GT;
         else
            Current_Instruction.Acc_Check_Type := LT;
         end if;
         Current_Instruction.Acc_Check := Long_Long_Integer'Value (GNAT.String_Split.Slice (S     => Split_String,
                                                                                            Index => 7));
      else
         Current_Instruction.Acc_Check_Type := None;
      end if;

      New_Instruction := new Instruction_Type'(Current_Instruction);

      Input_Instruction_List.Append (New_Instruction);

   end Get_Input;

   function Merge_Intervals (Input : in out Interval_List.List) return Interval_List.List is
      use type Interval_List.Cursor;

      Merged : Interval_List.List;
      Curr   : Hi_Lo_Type;

      Interval_Cursor : Interval_List.Cursor;
   begin
      if Input.Is_Empty then
         return Merged;
      end if;

      Interval_Sorting.Sort (Input);
      Merged.Append (Input.First_Element);

      Interval_Cursor := Input.First;
      Interval_List.Next (Interval_Cursor);

      while Interval_Cursor /= Interval_List.No_Element loop
         Curr := Interval_List.Element (Interval_Cursor);
         declare
            Prev : Hi_Lo_Type := Merged.Last_Element;
         begin
            if Curr.Lo <= Prev.Hi + 1 then
               Prev.Hi := Long_Long_Integer'Max (Prev.Hi, Curr.Hi);
               Merged.Replace_Element (Merged.Last, Prev);
            else
               Merged.Append (Curr);
            end if;
         end;
         Interval_List.Next (Interval_Cursor);
      end loop;

      return Merged;
   end Merge_Intervals;

   procedure Intersect (A_Lo_Hi   : in Hi_Lo_Type;
                        B_Lo_Hi   : in Hi_Lo_Type;
                        Intersect : out Hi_Lo_Type;
                        Valid     : out Boolean)
   is

      Hi : Long_Long_Integer;
      Lo : Long_Long_Integer;

   begin

      Lo := Long_Long_Integer'Max (A_Lo_Hi.Lo, B_Lo_Hi.Lo);
      Hi := Long_Long_Integer'Min (A_Lo_Hi.Hi, B_Lo_Hi.Hi);
      if Lo <= Hi
      then
         Intersect := Hi_Lo_Type'(Lo, Hi);
         Valid := True;
         return;
      end if;

      Valid := False;

   end Intersect;

   function Question_From_Answer (Kind  : in Long_Long_Integer;
                                  Val   : in Long_Long_Integer;
                                  Lo_Hi : in Hi_Lo_Type)
                                  return Hi_Lo_Type
   is
   begin
      if Kind = 1
      then
         return (Lo_Hi.Lo - Val, Lo_Hi.Hi - Val);
      else
         return (Val - Lo_Hi.Hi, Val - Lo_Hi.Lo);
      end if;
   end Question_From_Answer;

   function Part2 (Target : Long_Long_Integer := 2026)
                   return Long_Long_Integer
   is


      --  use type Instruction_List.Cursor;
      --  use type Interval_List.Cursor;

      --  Cursor    : Instruction_List.Cursor;

      Current_Instruction : Instruction_Access_Type;

      Intervals : Interval_List.List;

      --  Interval_Cursor : Interval_List.Cursor;

      Current_Interval : Hi_Lo_Type;

      Valid            : Boolean;

      Sum : Long_Long_Integer := 0;

      Inv : Hi_Lo_Type;
      Current_Intersect : Hi_Lo_Type;

   begin

      --  Part II
      --  tried brute forcing the test but that took an age, so a rethin is required
      --  we need to go backwards,
      --  after all, we know the answer - it's 2026 nominally
      --  so start with the last instruction and work backwards.
      --  at each point, obtain we know what the answer is, so work out the question
      --  for the ones without a test, this is easy, the question is the answer 'backwards'
      --  for the ones with a test, there are 2 questions, one where the test passes,
      --  and one where it fails, so keep track of each
      --  this allows us to generate a hi/lo range of possible answers for each
      --  question, but at some point the check will become invalid because
      --  the lo will exceed the hi, so we can discard
      --  also, we need to continually adjust the previous ranges by any newly
      --  calculated ones
      --  at the end we will end up with a series of hi/lo ranges
      --  the sum of which will give the numbers that solve
      --  we can also merge adjoining ranges

      Intervals.Append ((Target, Target));

      --  isn't 2012 great - you can loop over containers directly as they
      --  are now part of the language - I really must read my Barnes!!
      --  Cursor := Instruction_List.Last (Container => Input_Instruction_List);
      --  while Cursor /= Instruction_List.No_Element
      for Cursor Of reverse Input_Instruction_List
      loop

         declare
            Nxt : Interval_List.List;
         begin
            --  Current_Instruction := Instruction_List.Element(Cursor);
            Current_Instruction := Cursor;

            --  Interval_Cursor := Intervals.First;

            for Interval_Cursor Of Intervals
            --  while Interval_Cursor /= Interval_List.No_Element
            loop
               --  Current_Interval := Interval_List.Element (Position => Interval_Cursor);
               Current_Interval := Interval_Cursor;

               Inv := Question_From_Answer (Kind  => Current_Instruction.Acc_Multplier,
                                            Val   => Current_Instruction.Numeral,
                                            Lo_Hi => Current_Interval);

               if Current_Instruction.Acc_Check_Type = None
               then
                  Nxt.Append ((Inv));
               else
                  if Current_Instruction.Acc_Check_Type = Lt
                  then

                     Intersect (A_Lo_Hi   => Inv,
                                B_Lo_Hi   => (NEG_INF, Current_Instruction.Acc_Check - 1),
                                Intersect => Current_Intersect,
                                Valid     => Valid);

                     if Valid
                     then
                        Nxt.Append (Current_Intersect);
                     end if;

                     Intersect (A_Lo_Hi   => Current_Interval,
                                B_Lo_Hi   => (Current_Instruction.Acc_Check, POS_INF),
                                Intersect => Current_Intersect,
                                Valid     => Valid);

                     if Valid
                     then
                        Nxt.Append (Current_Intersect);
                     end if;
                  else
                     Intersect (A_Lo_Hi   => Inv,
                                B_Lo_Hi   => (Current_Instruction.Acc_Check + 1, POS_INF),
                                Intersect => Current_Intersect,
                                Valid     => Valid);

                     if Valid
                     then
                        Nxt.Append (Current_Intersect);
                     end if;

                     Intersect (A_Lo_Hi   => Current_Interval,
                                B_Lo_Hi   => (NEG_INF, Current_Instruction.Acc_Check),
                                Intersect => Current_Intersect,
                                Valid     => Valid);

                     if Valid
                     then
                        Nxt.Append (Current_Intersect);
                     end if;
                  end if;
               end if;
               --  Interval_List.Next (Interval_Cursor);

            end loop;

            Intervals := Merge_Intervals (Nxt);
         end;

         --  Instruction_List.Previous (Cursor);

      end loop;

      --  Interval_Cursor := Intervals.First;

      for Interval_Cursor Of Intervals
      --  while Interval_Cursor /= Interval_List.No_Element
      loop
         --  Current_Interval := Interval_List.Element (Position => Interval_Cursor);
         Current_Interval := Interval_Cursor;
         Sum := @ + (Current_Interval.Hi - Current_Interval.Lo + 1);

         --  Interval_List.Next (Interval_Cursor);
      end loop;

      return Sum;

   end Part2;

   procedure Run is

      --  use type Instruction_List.Cursor;

      --  Cursor : Instruction_List.Cursor;

      Current_Instruction : Instruction_Access_Type;

      Input_File   : Ada.Text_IO.File_Type;

      Acc : Long_Long_Integer := 2026;

      Part_II_Count : Long_Long_Integer := 0;

   begin
      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day11_2026.txt");

      while not Ada.Text_IO.End_Of_File (Input_File) loop
         Get_Input (S => Input_File);
      end loop;

      --  Cursor := Instruction_List.First (Container => Input_Instruction_List);

      for Cursor Of Input_Instruction_List
      --  while Cursor /= Instruction_List.No_Element
      loop
            --  Current_Instruction := Instruction_List.Element (Position => Cursor);
         Current_Instruction := Cursor;

         if Current_Instruction.Acc_Check_Type = Gt
         then
            if Acc > Current_Instruction.Acc_Check
            then
               Acc := (Acc * Current_Instruction.Acc_Multplier) + Current_Instruction.Numeral;
            end if;
         elsif Current_Instruction.Acc_Check_Type = Lt
         then
            if Acc < Current_Instruction.Acc_Check
            then
               Acc := (Acc * Current_Instruction.Acc_Multplier) + Current_Instruction.Numeral;
            end if;
         else
            Acc := (Acc * Current_Instruction.Acc_Multplier) + Current_Instruction.Numeral;
         end if;

         --  Cursor := Instruction_List.Next (Cursor);
      end loop;

      Ada.Text_IO.Put_Line ("Part I Acc " & Acc'Img);

      Part_II_Count := Part2;

      Ada.Text_IO.Put_Line ("Part II Count " & Part_II_Count'Img);

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day11_2026;
