with Ada.Strings.Maps;
with Ada.Strings.Unbounded;
with Ada.Strings.Unbounded.Text_IO;
with Ada.Text_IO;

with Ada.Containers.Vectors;

package body Day9_2026 is

   --     --- Day 9: Peaceful Parlor ---
   --  The Elves don't actually need a shipment of anything from this ice cream parlor. They just wanted to stop for ice cream.
   --
   --  You all head inside and start to order when the staff there politely inform you that their soft serve machine is currently broken. Seeing the look of dismay on the Elves' faces, you sigh and ask for a screwdriver.
   --
   --  The inside of the machine is a tangled mess of wires. You locate the mainboard and discover that something has damaged most of the traces! The side with all the components seems fine, so you make a quick sketch of the damaged side (your puzzle input).
   --
   --  The mainboard uses an unusual design; everything is aligned to a grid. Each position on the grid contains one of the following tiles:
   --
   --  # is an obstruction; no traces can pass through this tile.
   --  . is a damaged trace. A trace clearly was supposed to be here, but you can't tell what shape it needs to be.
   --  | is a vertical trace. It connects to the tiles above and below it.
   --  - is a horizontal trace. It connects to its left and right.
   --  The last four types of tiles are all corner-shaped traces:
   --  F connects to the tile below it and the tile to the right.
   --  7 connects to the tile below it and the tile to the left.
   --  L connects to the tile above it and the tile to the right.
   --  J connects to the tile above it and the tile to the left.
   --  Every tile on this side of the mainboard is supposed to be either an obstruction or a trace; you just need to figure out what the damaged traces are supposed to be. Fortunately, if you can figure out the traces, the ice cream parlor has a PCB printer you can use to make a replacement mainboard.
   --
   --  You aren't sure why, but on this side of the mainboard, traces always seem to connect in exactly two directions. (There are no T-shaped junctions, for example.) With that knowledge, you should be able to work out what some of the damaged traces must be!
   --
   --  For example:
   --
   --  ...#..
   --  ......
   --  F...F.
   --  L..7..
   --  ......
   --  ...#..
   --  This mainboard has many damaged traces, but there are a few damaged traces that could only possibly be a single shape. For instance, the top left corner must be an F shape, since there is no trace above it or to its left:
   --
   --  F..#..
   --  ......
   --  F...F.
   --  L..7..
   --  ......
   --  ...#..
   --  Similarly, the damaged trace just left of the topmost obstruction must be a 7 shape, since it can't connect to anything above it, nor can it connect to an obstruction:
   --
   --  F.7#..
   --  ......
   --  F...F.
   --  L..7..
   --  ......
   --  ...#..
   --  Now, there is enough information to deduce the shape of the trace between those two: it must be a - shape, since there are already two adjacent traces connecting to it:
   --
   --  F-7#..
   --  ......
   --  F...F.
   --  L..7..
   --  ......
   --  ...#..
   --  Continuing in this way, deduce the shape of as many of the damaged traces as you can. In this example, you would end up with this:
   --
   --  F-7#F7
   --  L.....
   --  F..JF.
   --  L..7..
   --  F.....
   --  L-J#LJ
   --  The Elves are worried about how long the new mainboard will take to print. Each trace requires a different number of microseconds to print:
   --
   --  | takes 2 microseconds to print.
   --  - takes 3 microseconds to print.
   --  F takes 5 microseconds to print.
   --  7 takes 7 microseconds to print.
   --  L takes 11 microseconds to print.
   --  J takes 13 microseconds to print.
   --  However, these are only the base print times; to find the actual print time of a tile, you need to multiply the base print time by the tile's position factor. The position factor starts at 1; it goes up by 1 for each tile between this tile and the top edge of the board, and it goes up by 1000 for each tile between this tile and the left edge of the board.
   --
   --  So, the print time of a tile in the top-left corner would be multiplied by a position factor of 1 (1 + 0 + 0), whereas the print time of a tile in the bottom-right corner of a board which is 26 tiles tall and 3 tiles wide would be multiplied by a position factor of 2026 (1 + 25 + 2000). (If that bottom-right tile were a J shape, it would take a total of 26338 microseconds (13 * 2026) to print that one trace.)
   --
   --  You can estimate how long the new mainboard will take to print by adding up the print time of all of the traces you know about so far. (Don't add any time for obstructions or for damaged traces that you can't deduce the shape of.) In the above example, counting the undamaged traces and the traces that you can deduce must be a specific shape, the total print time would be 290521 microseconds.
   --
   --  This tiny mainboard would take 50104 microseconds to print:
   --
   --  F-7
   --  |#|
   --  L-J
   --  This larger mainboard has a lot of damaged traces:
   --
   --  ..........
   --  .|.F..|...
   --  ..|....-..
   --  ...L.F-..J
   --  L...#...-.
   --  .....-...|
   --  ..7#L..|..
   --  |.........
   --  ..||..-.-.
   --  ..........
   --  After deducing the shapes of as many traces as possible, this resulting mainboard would take 1853455 microseconds to print:
   --
   --  F7F-.....7
   --  |||F..|L..
   --  ..||FJL-..
   --  ...LJF-..J
   --  L..7#L..-7
   --  F..JF-.F7|
   --  |F7#L..|||
   --  |||F...JLJ
   --  ||||..---7
   --  LJLJL----J
   --  Deduce the shapes of as many damaged traces as you can on the soft serve machine's mainboard. How many microseconds would it take to print a partially-repaired mainboard with as many traces as you can deduce?

   --     --- Part Two ---
   --  It still isn't clear where the remaining damaged traces need to go, so you analyze the components on the other side of the mainboard. After some careful scrutiny (and accidentally poking yourself at least once with a particularly sharp bit of wire), you determine that the machine will only function if every trace on the board forms a single connected circuit.
   --
   --  You'll need to deduce the shape of every damaged trace on the board so that all of the traces form a single giant closed loop. Consider again where the first example from above left off:
   --
   --  F-7#F7
   --  L.....
   --  F..JF.
   --  L..7..
   --  F.....
   --  L-J#LJ
   --  You can repair the rest of the damaged traces to make a single closed loop like this:
   --
   --  F-7#F7
   --  L7|FJ|
   --  FJLJFJ
   --  L7F7L7
   --  FJ|L7|
   --  L-J#LJ
   --  Printing the above mainboard would take 662985 microseconds.
   --
   --  The larger example mainboard from above can be repaired like this:
   --
   --  F7F-7F7F-7
   --  |||FJ||L7|
   --  ||||FJL-J|
   --  |LJLJF---J
   --  L--7#L---7
   --  F--JF-7F7|
   --  |F7#L7||||
   --  |||F7|LJLJ
   --  |||||L---7
   --  LJLJL----J
   --  This larger mainboard would take 2663193 microseconds to print.
   --
   --  Figure out how to fully repair every damaged trace in the soft serve machine's mainboard. How many microseconds would it take to print?

   type Direction_Type is (L, R, U, D);

   type Coord_Type is record
      Row : Integer;
      Col : Integer;
   end record;

   package Pcb_Vector_Type is new Ada.Containers.Vectors (Index_Type   => Positive,
                                                          Element_Type => Ada.Strings.Unbounded.String_Access,
                                                          "="          => Ada.Strings.Unbounded."=");

   Pcb : Pcb_Vector_Type.Vector;

   function Get_Input (S : in Ada.Text_IO.File_Type) return Ada.Strings.Unbounded.String_Access
   is

      USV : constant Ada.Strings.Unbounded.Unbounded_String :=
              Ada.Strings.Unbounded.Text_IO.Get_Line (S);

   begin

      return new String'('#' & Ada.Strings.Unbounded.To_String (Source => USV) & '#');

   end Get_Input;


   type Visited_Type is array (Positive range <>, Positive range <>) of Boolean;
   type Visited_Access_Type is access all Visited_Type;
   type Path_Type is array (Long_Long_Integer range <>) of Coord_Type;
   type Path_Access_Type is access all Path_Type;

   type Next_Element_Location_Type is array (Direction_Type) of Coord_Type;

   Next_Element_Location : constant Next_Element_Location_Type := (U => (-1, 0),
                                                                   D => (1, 0),
                                                                   L => (0, -1),
                                                                   R => (0, 1));

   --  create a set of character maps, the first set shows what would be connectable from an
   --  appropriate adjacent element (e.g. connectable_down is for the element below connecting upwards)
   --  the second set indicates if the adjacent element has been blocked from connecting
   --  e.g. blocks_left is for the element adjacent to the right

   Connectable_Down  : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "|7F");
   Connectable_Up    : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "|LJ");
   Connectable_Right : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "-FL");
   Connectable_Left  : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "-7J");

   Blocks_Left  : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "#FL|");
   Blocks_Right : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "#7J|");
   Blocks_Up    : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "#F7-");
   Blocks_Down  : constant Ada.Strings.Maps.Character_Set := Ada.Strings.Maps.To_Set (Sequence => "#LJ-");

   Hash_Count   : Long_Long_Integer := 0;

   Total_Cells : Long_Long_Integer := 0;

   Damaged_Count : Long_Long_Integer := 0;

   Check_Row_Index : Natural;
   Check_Col_Index : Natural;

   Path    : Path_Access_Type;
   Visited : Visited_Access_Type;

   function Generate_Next_Direction (Current_Direction : in Direction_Type;
                                     Element           : in Character)
                                     return Direction_Type
   is
   begin
      case Current_Direction is
         when L =>
            case Element is
               when '|' =>
                  return L;
               when '7' =>
                  return L;
               when 'F' =>
                  return D;
               when 'L' =>
                  return U;
               when 'J' =>
                  return L;
               when '-' =>
                  return L;
                  --  default for these as invalid for this use case
               when '.' =>
                  return L;
               when '#' =>
                  return L;
               when others =>
                  return L;
            end case;
         when R =>
            case Element is
               when '|' =>
                  return L;
               when '7' =>
                  return D;
               when 'F' =>
                  return L;
               when 'L' =>
                  return L;
               when 'J' =>
                  return U;
               when '-' =>
                  return R;
                  --  default for these as invalid for this use case
               when '.' =>
                  return L;
               when '#' =>
                  return L;
               when others =>
                  return L;
            end case;
         when U =>
            case Element is
               when '|' =>
                  return U;
               when '7' =>
                  return L;
               when 'F' =>
                  return R;
               when 'L' =>
                  return L;
               when 'J' =>
                  return L;
               when '-' =>
                  return L;
                  --  default for these as invalid for this use case
               when '.' =>
                  return L;
               when '#' =>
                  return L;
               when others =>
                  return L;
            end case;
         when D =>
            case Element is
               when '|' =>
                  return D;
               when '7' =>
                  return L;
               when 'F' =>
                  return L;
               when 'L' =>
                  return R;
               when 'J' =>
                  return L;
               when '-' =>
                  return L;
                  --  default for these as invalid for this use case
               when '.' =>
                  return L;
               when '#' =>
                  return L;
               when others =>
                  return L;
            end case;
      end case;
   end Generate_Next_Direction;

   function Row_Multiplier (Row    : in Natural;
                            Column : in Natural)
                            return Long_Long_Integer
   is
   begin
      --  inserted # row at bottom and top, and # at start at end of each row
      --  so the offsets for the calc are '2' (the instructions are based on a '1' initial index)
      return Long_Long_Integer (1 + (Row - 2) + (Column - 2) * 1000);
   end Row_Multiplier;

   function Element_Time (Pcb_Element : in Character)
                          return Long_Long_Integer
   is
   begin
      case Pcb_Element is
         when '|' =>
            return 2;
         when '-' =>
            return 3;
         when 'F' =>
            return 5;
         when '7' =>
            return 7;
         when 'L' =>
            return 11;
         when 'J' =>
            return 13;
         when others  =>
            return 0;
      end case;
   end Element_Time;

   function Calc_Print_Time
     return Long_Long_Integer
   is
      Print_Time : Long_Long_Integer := 0;
      Row_Index  : Natural := 1;
   begin
      for Row of Pcb
      loop
         for Column in Row.all'Range
         loop
            Print_Time := @ + Row_Multiplier (Row_Index, Column) * Element_Time (Row (Column));
         end loop;
         Row_Index := @ + 1;
      end loop;

      return Print_Time;
   end Calc_Print_Time;


   function Is_Adjacent (Y1 : in Integer;
                         X1 : in Integer;
                         Y2 : in Integer;
                         X2 : in Integer)
     return Boolean
   is
   begin
      return (abs(Y1 - Y2) + abs(X1 - X2)) = 1;
   end Is_Adjacent;

   function Generate_Path (First_Time        : Boolean;
                           Current_Row_Index : Natural;
                           Current_Col_Index : Natural;
                           Direction         : Direction_Type;
                           Step              : in Long_Long_Integer)
                           return Boolean
   is

      Next_Element    : Character;
      Current_Element : Character;

      Next_Direction : Direction_Type;

      Next_Row_Index : Natural;
      Next_Col_Index : Natural;

      Valid : Boolean := False;

      Result  : Boolean;
      Result1 : Boolean := False;
      Result2 : Boolean := False;
      Result3 : Boolean := False;

      Next_Sequence : Ada.Strings.Maps.Character_Sequence (1 .. 3);

      Row           : Ada.Strings.Unbounded.String_Access;

      Current_Direction : Direction_Type := Direction;
      Row_Index : Natural := Current_Row_Index;
      Col_Index : Natural := Current_Col_Index;

      procedure Generate_For_Next_Sequence
      is
      begin

         Visited (Next_Row_Index, Next_Col_Index) := True;

         Damaged_Count := @ - 1;
         Pcb.Element (Index => Next_Row_Index) (Next_Col_Index) := Next_Sequence (1);

         Result1 := Generate_Path (First_Time        => False,
                                   Current_Row_Index => Next_Row_Index,
                                   Current_Col_Index => Next_Col_Index,
                                   Direction         => Generate_Next_Direction (Current_Direction, Next_Sequence (1)),
                                   Step              => Step + 1);

         --  if not Result1
         --  then
            Pcb.Element (Index => Next_Row_Index) (Next_Col_Index) := Next_Sequence (2);
            Result2 := Generate_Path (First_Time        => False,
                                      Current_Row_Index => Next_Row_Index,
                                      Current_Col_Index => Next_Col_Index,
                                      Direction         => Generate_Next_Direction (Current_Direction, Next_Sequence (2)),
                                      Step              => Step + 1);
         --  end if;

         --  if not Result2 and not Result1
         --  then
            Pcb.Element (Index => Next_Row_Index) (Next_Col_Index) := Next_Sequence (3);
            Result3 := Generate_Path (First_Time        => False,
                                      Current_Row_Index => Next_Row_Index,
                                      Current_Col_Index => Next_Col_Index,
                                      Direction         => Generate_Next_Direction (Current_Direction, Next_Sequence (3)),
                                      Step              => Step + 1);
         --  end if;

         Result := Result1 or Result2 or Result3;

         if (not Is_Adjacent (Current_Row_Index, Current_Col_Index, Path(1).Row, Path(1).Col))
         then
            Damaged_Count := @ + 1;

            Pcb.Element (Index => Next_Row_Index) (Next_Col_Index) := '.';

            Visited (Next_Row_Index, Next_Col_Index) := False;
         end if;
      end Generate_For_Next_Sequence;

   begin

      Path (Step) := (Current_Row_Index, Current_Col_Index);

      --  Ada.Text_Io.Put_Line(Step'Img & " " & Damaged_Count'Img);

      if Step = Total_Cells
      then

         Ada.Text_Io.Put_Line ("Part II(x) " & Current_Row_Index'Img & " " & Current_Col_Index'Img
                               & " " & Path (1).Row'Img & " " & Path (1).Col'Img);
         If Is_Adjacent (Current_Row_Index, Current_Col_Index, Path(1).Row, Path(1).Col)
         then
            Ada.Text_IO.Put_Line ("Part II(x) : Back To Start " & Long_Long_Integer'Image (Calc_Print_Time));
            return True;
         else
            Ada.Text_IO.Put_Line ("Part II(x) : Back To Start - not adjacent " & Long_Long_Integer'Image (Calc_Print_Time));
            return False;
         end if;
      end if;

      --  Part II - attempt 1
      --  using the results from part 1, see if we can form a path, create a count of the #
      --  and this will give us the number of points that must be visited (row*col - #)
      --  counter above in the part I loop above

      --  start point, so go right from here, as it's a circular path, it shouldn't matter
      if (First_Time)
      then
         Row := Pcb.Element(Index => 2);
         for X in Row.all'First .. Row.all'Last
         loop
            Current_Element := Row(X);
            if Current_Element /= '.' and then Current_Element /= '#'
            then
               case Current_Element is
                  when 'J' =>
                     Current_Direction := L;
                  when 'L' =>
                     Current_Direction := L;
                  when '7' | 'F' | '-' =>
                     Current_Direction := D;
                     Row_Index := Natural(Pcb.Find_Index(Row));
                     Col_Index := Natural (X);
                     Check_Col_Index := Col_Index;
                     Check_Row_Index := Row_Index;
                     Visited(Check_Row_Index, Check_Col_Index) := True;
                     Path (1) := (Check_Row_Index, Check_Col_Index);
                     exit;
                  when '|' =>
                     Current_Direction := L;
                  when others =>
                     Current_Direction := L;
               end case;
            end if;
         end Loop;
      else
         Current_Element := Pcb.Element (Index => Row_Index) (Col_Index);
      end if;

      Next_Row_Index := Row_Index + Next_Element_Location (Current_Direction).Row;
      Next_Col_Index := Col_Index + Next_Element_Location (Current_Direction).Col;
      Next_Element := Pcb.Element (Index => Next_Row_Index) (Next_Col_Index);

      Valid := True;

      case Current_Direction is
         when L =>
            Valid := Ada.Strings.Maps.Is_In (Next_Element, Connectable_Right);
            if Valid
            then
               case Next_Element is
                  when '-' =>
                     Next_Direction := L;
                  when 'F' =>
                     Next_Direction := D;
                  when 'L' =>
                     Next_Direction := U;
                  when others =>
                     Valid := False;
               end case;
            end if;
         when R =>
            Valid := Ada.Strings.Maps.Is_In (Next_Element, Connectable_Left);
            if Valid
            then
               case Next_Element is
                  when '-' =>
                     Next_Direction := R;
                  when '7' =>
                     Next_Direction := D;
                  when 'J' =>
                     Next_Direction := U;
                  when others =>
                     Valid := False;
               end case;
            end if;
         when U =>
            Valid := Ada.Strings.Maps.Is_In (Next_Element, Connectable_Down);
            if Valid
            then
               case Next_Element is
                  when '|' =>
                     Next_Direction := U;
                  when '7' =>
                     Next_Direction := L;
                  when 'F' =>
                     Next_Direction := R;
                  when others =>
                     Valid := False;
               end case;
            end if;
         when D =>
            Valid := Ada.Strings.Maps.Is_In (Next_Element, Connectable_Up);
            if Valid
            then
               case Next_Element is
                  when '|' =>
                     Next_Direction := D;
                  when 'L' =>
                     Next_Direction := R;
                  when 'J' =>
                     Next_Direction := L;
                  when others =>
                     Valid := False;
               end case;
            end if;
      end case;

      if Visited (Next_Row_Index, Next_Col_Index)
      then
         return False;
      end if;

      for X in 1 .. Step - 1
      loop
         if Path (X) = (Next_Row_Index, Next_Col_Index)
         then
            Ada.Text_IO.Put_Line ("circular");
            return False;
         end if;
      end loop;

      if Valid
      then
         Visited (Next_Row_Index, Next_Col_Index) := True;

         if Generate_Path (First_Time        => False,
                           Current_Row_Index => Next_Row_Index,
                           Current_Col_Index => Next_Col_Index,
                           Direction         => Next_Direction,
                           Step              => Step + 1)
         then
            return True;
         end if;

         Visited (Next_Row_Index, Next_Col_Index) := False;

      end if;

      --  ok - based on the next character, we can't go in that direction currently
      --  if it was a pre-filled character or a Part I character, then that must be an error
      --  but ignore for the moment
      --  if it's from a recursive guess, then we can abandon this path as it can't generate
      --  a solution
      --  if it's not valid because it's a '.', then substitute the allowable characters for that
      --  path, and try going again
      --  for '#' we can just abandon as we can't go in that direction whatever
      case Next_Element is
         when '.' =>
            case Current_Element is
               when 'J' =>
                  case Current_Direction is
                     when L =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Right);
                        Generate_For_Next_Sequence;
                     when R | D =>
                        Result := False;
                     when U =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Down);
                        Generate_For_Next_Sequence;
                  end case;
               when 'L' =>
                  case Current_Direction is
                     when L | D =>
                        Result := False;
                     when R =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Left);
                        Generate_For_Next_Sequence;
                     when U =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Down);
                        Generate_For_Next_Sequence;
                  end case;
               when '7' =>
                  case Current_Direction is
                     when L =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Right);
                        Generate_For_Next_Sequence;
                     when R | U =>
                        Result := False;
                     when D =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Up);
                        Generate_For_Next_Sequence;
                  end case;
               when 'F' =>
                  case Current_Direction is
                     when L | U =>
                        Result := False;
                     when R =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Left);
                        Generate_For_Next_Sequence;
                     when D =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Up);
                        Generate_For_Next_Sequence;
                  end case;
               when '-' =>
                  case Current_Direction is
                     when L =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Right);
                        Generate_For_Next_Sequence;
                     when R =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Left);
                        Generate_For_Next_Sequence;
                     when U | D =>
                        Result := False;
                  end case;
               when '|' =>
                  case Current_Direction is
                     when L | R =>
                        Result := False;
                     when U =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Down);
                        Generate_For_Next_Sequence;
                     when D =>
                        Next_Sequence := Ada.Strings.Maps.To_Sequence (Connectable_Up);
                        Generate_For_Next_Sequence;
                  end case;
               when others =>
                  --  '.' or '#' but is an error if we get here
                  Result := False;
            end case;
         when '#' | 'J' | 'L' | '7' | 'F' | '-' | '|' =>
            --  can't go in this direction
            Result := False;
         when others =>
            Result := False;
      end case;

      return Result;

   end Generate_Path;

   procedure Run is

      use type Pcb_Vector_Type.Vector;
      use type Pcb_Vector_Type.Cursor;
      use type Ada.Strings.Unbounded.String_Access;

      Input_File   : Ada.Text_IO.File_Type;

      First_Row : Boolean := True;

      All_Hashes : Ada.Strings.Unbounded.String_Access;

      Row      : Ada.Strings.Unbounded.String_Access;
      Prev_Row : Ada.Strings.Unbounded.String_Access;
      Next_Row : Ada.Strings.Unbounded.String_Access;

      Damaged_Replaced : Boolean;

      Element_Left  : Character;
      Element_Right : Character;
      Element_Above : Character;
      Element_Below : Character;

      Result        : Boolean;

      Row_Index : Natural;

   begin

      Ada.Text_IO.Open
        (File => Input_File,
         Mode => Ada.Text_IO.In_File,
         Name => "day9_2026.txt");

      while not Ada.Text_IO.End_Of_File (Input_File) loop

         declare

            Current_String : constant Ada.Strings.Unbounded.String_Access := Get_Input (Input_File);

         begin

            if First_Row
            then
               All_Hashes := new String'(Current_String'First .. Current_String'Last => '#');
               Pcb := @ & All_Hashes;

               First_Row := False;
            end if;
            Pcb := @ & Current_String;

         end;

      end loop;

      Pcb := @ & All_Hashes;

      Damaged_Replaced := True;

      Visited := new Visited_Type (1 .. Positive (Pcb.Length), 1 .. Pcb.First_Element.all'Length);
      Visited.all := (others => (others => False));
      Path := new Path_Type (1 .. Long_Long_Integer (Pcb.Length)*Pcb.First_Element.all'Length);

      while Damaged_Replaced
      loop
         Damaged_Replaced := False;
         for Row_Cursor in Pcb.Iterate
         loop
            Row := Pcb_Vector_Type.Element (Position => Row_Cursor);

            if Row_Cursor = Pcb.First
              or else
                Row_Cursor = Pcb.Last
            then
               null;
            else
               Next_Row := Pcb_Vector_Type.Element (Position => Pcb_Vector_Type.Next (Row_Cursor));

               for Column in Natural range Row.all'First + 1 .. Row.all'Last - 1
               loop
                  Element_Left  := Row (Column - 1);
                  Element_Right := Row (Column + 1);
                  Element_Above := Prev_Row (Column);
                  Element_Below := Next_Row (Column);

                  case Row (Column) is
                  when '.' =>
                     --  Set to '-' if left and right are elements pointing to it or up and down block it.
                     if (Ada.Strings.Maps.Is_In (Element_Left, Connectable_Right)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Right, Connectable_Left))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Above, Blocks_Down)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Below, Blocks_Up))
                     then
                        Row (Column) := '-';
                        Damaged_Replaced := True;
                     end if;
                     --  Set to '|' if up and down are elements pointing to it or left and right block it.
                     if (Ada.Strings.Maps.Is_In (Element_Above, Connectable_Down)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Below, Connectable_Up))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Left, Blocks_Right)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Right, Blocks_Left))
                     then
                        Row (Column) := '|';
                        Damaged_Replaced := True;
                     end if;
                     --  Set to 'F' if down and right are elements pointing to it or left and up block it.
                     if (Ada.Strings.Maps.Is_In (Element_Below, Connectable_Up)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Right, Connectable_Left))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Left, Blocks_Right)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Above, Blocks_Down))
                     then
                        Row (Column) := 'F';
                        Damaged_Replaced := True;
                     end if;
                     --  Set to '7' if left and down are elements pointing to it or up and right block to it.
                     if (Ada.Strings.Maps.Is_In (Element_Below, Connectable_Up)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Left, Connectable_Right))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Above, Blocks_Down)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Right, Blocks_Left))
                     then
                        Row (Column) := '7';
                        Damaged_Replaced := True;
                     end if;
                     --  Set to 'J' if up and left are elements pointing to it or right and down block it.
                     if (Ada.Strings.Maps.Is_In (Element_Above, Connectable_Down)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Left, Connectable_Right))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Right, Blocks_Left)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Below, Blocks_Up))
                     then
                        Row (Column) := 'J';
                        Damaged_Replaced := True;
                     end if;
                     --  Set to 'L' if up and right are elements pointing to it or left and down block it.
                     if (Ada.Strings.Maps.Is_In (Element_Above, Connectable_Down)
                         and then
                         Ada.Strings.Maps.Is_In (Element_Right, Connectable_Left))
                       or else
                         (Ada.Strings.Maps.Is_In (Element_Left, Blocks_Right)
                          and then
                          Ada.Strings.Maps.Is_In (Element_Below, Blocks_Up))
                     then
                        Row (Column) := 'L';
                        Damaged_Replaced := True;
                     end if;

                  when '#' =>
                     Hash_Count := @ + 1;
                  when 'J' | 'L' | '7' | 'F' | '-' | '|' =>
                     null;
                  when others =>
                     null;
                  end case;
               end loop;
            end if;
            Prev_Row := Row;
         end loop;
      end loop;

      Ada.Text_IO.Put_Line ("Part I : Print Time " & Long_Long_Integer'Image (Calc_Print_Time));

      for Row_Cursor in Pcb.Iterate
      loop
         Row := Pcb_Vector_Type.Element (Position => Row_Cursor);
         Row_Index := Natural (Pcb.Find_Index (Row));

         for Column in Natural range Row.all'First .. Row.all'Last
         loop
            if Row (Column) = '.'
            then
               Damaged_Count := @ + 1;
            end if;

            if Row (Column) /= '#'
            then
               Total_Cells := @ + 1;
            else
               Visited (Row_Index, Column) := True;
            end if;
         end loop;
      end loop;

      Ada.Text_IO.Put_Line ("Part II - Damaged Count " & Damaged_Count'Img & " Hash_Count " & Hash_Count'Img);

      Result := Generate_Path (First_Time        => True,
                               Current_Row_Index => 1,
                               Current_Col_Index => 1,
                               Direction         => L,
                               Step              => 1);

      Ada.Text_IO.Put_Line ("Part II Complete " & Result'Img);

      Ada.Text_IO.Close (Input_File);

   end Run;

end Day9_2026;
