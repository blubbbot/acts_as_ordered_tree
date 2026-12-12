# coding: utf-8

require 'active_support/core_ext/string/inflections'

module Arel
  module Nodes
    # Arel ships its own Case/When/Else since Arel 7 (Rails 5). Only define
    # these for older versions; redefining Case drops its constructor
    # argument and breaks Rails' Arel::Predications#when.
    unless defined?(Arel::Nodes::Case)
      # Case node
      #
      # @example
      #   switch.when(table[:x].gt(1), table[:y]).else(table[:z])
      #   # CASE WHEN "table"."x" > 1 THEN "table"."y" ELSE "table"."z" END
      #   switch.when(table[:x].gt(1)).then(table[:y]).else(table[:z])
      class Case < Arel::Nodes::NodeExpression
        attr_reader :conditions, :default

        def initialize
          @conditions = []
          @default = nil
        end

        def when(condition, expression = nil)
          @conditions << When.new(condition, expression)
          self
        end

        def then(expression)
          @conditions.last.right = expression
          self
        end

        def else(expression)
          @default = Else.new(expression)
          self
        end
      end

      class When < Arel::Nodes::Binary
      end

      class Else < Arel::Nodes::Unary
      end
    end
  end

  module Visitors
    class DepthFirst < Arel::Visitors::Visitor

      def initialize(block = nil)
        @block = block || Proc.new
        super()
      end

      # private
        def visit(o, _ = nil)
          super
          @block.call o
        end

        def unary(o)
          visit o.expr
        end
        alias :visit_Arel_Nodes_Else              :unary
        alias :visit_Arel_Nodes_Group             :unary
        alias :visit_Arel_Nodes_Cube              :unary
        alias :visit_Arel_Nodes_RollUp            :unary
        alias :visit_Arel_Nodes_GroupingSet       :unary
        alias :visit_Arel_Nodes_GroupingElement   :unary
        alias :visit_Arel_Nodes_Grouping          :unary
        alias :visit_Arel_Nodes_Having            :unary
        alias :visit_Arel_Nodes_Lateral           :unary
        alias :visit_Arel_Nodes_Limit             :unary
        alias :visit_Arel_Nodes_Not               :unary
        alias :visit_Arel_Nodes_Offset            :unary
        alias :visit_Arel_Nodes_On                :unary
        alias :visit_Arel_Nodes_Ordering          :unary
        alias :visit_Arel_Nodes_Ascending         :unary
        alias :visit_Arel_Nodes_Descending        :unary
        alias :visit_Arel_Nodes_UnqualifiedColumn :unary
        alias :visit_Arel_Nodes_OptimizerHints    :unary
        alias :visit_Arel_Nodes_ValuesList        :unary

        def function(o)
          visit o.expressions
          visit o.alias
          visit o.distinct
        end
        alias :visit_Arel_Nodes_Avg    :function
        alias :visit_Arel_Nodes_Exists :function
        alias :visit_Arel_Nodes_Max    :function
        alias :visit_Arel_Nodes_Min    :function
        alias :visit_Arel_Nodes_Sum    :function

        def visit_Arel_Nodes_NamedFunction(o)
          visit o.name
          visit o.expressions
          visit o.distinct
          visit o.alias
        end

        def visit_Arel_Nodes_Count(o)
          visit o.expressions
          visit o.alias
          visit o.distinct
        end

        def visit_Arel_Nodes_Case(o)
          visit o.case
          visit o.conditions
          visit o.default
        end

        def nary(o)
          o.children.each { |child| visit child }
        end
        alias :visit_Arel_Nodes_And :nary
        alias :visit_Arel_Nodes_Or  :nary if defined?(Arel::Nodes::Nary) && Arel::Nodes::Or <= Arel::Nodes::Nary

        def binary(o)
          visit o.left
          visit o.right
        end
        alias :visit_Arel_Nodes_As                 :binary
        alias :visit_Arel_Nodes_Assignment         :binary
        alias :visit_Arel_Nodes_Between            :binary
        alias :visit_Arel_Nodes_Concat             :binary
        alias :visit_Arel_Nodes_DeleteStatement    :binary
        alias :visit_Arel_Nodes_DoesNotMatch       :binary
        alias :visit_Arel_Nodes_Equality           :binary
        alias :visit_Arel_Nodes_FullOuterJoin      :binary
        alias :visit_Arel_Nodes_GreaterThan        :binary
        alias :visit_Arel_Nodes_GreaterThanOrEqual :binary
        alias :visit_Arel_Nodes_In                 :binary
        alias :visit_Arel_Nodes_InfixOperation     :binary
        alias :visit_Arel_Nodes_JoinSource         :binary
        alias :visit_Arel_Nodes_InnerJoin          :binary
        alias :visit_Arel_Nodes_LessThan           :binary
        alias :visit_Arel_Nodes_LessThanOrEqual    :binary
        alias :visit_Arel_Nodes_Matches            :binary
        alias :visit_Arel_Nodes_NotEqual           :binary
        alias :visit_Arel_Nodes_NotIn              :binary
        alias :visit_Arel_Nodes_NotRegexp          :binary
        alias :visit_Arel_Nodes_IsNotDistinctFrom  :binary
        alias :visit_Arel_Nodes_IsDistinctFrom     :binary
        alias :visit_Arel_Nodes_Or                 :binary unless defined?(Arel::Nodes::Nary) && Arel::Nodes::Or <= Arel::Nodes::Nary
        alias :visit_Arel_Nodes_OuterJoin          :binary
        alias :visit_Arel_Nodes_Regexp             :binary
        alias :visit_Arel_Nodes_RightOuterJoin     :binary
        alias :visit_Arel_Nodes_TableAlias         :binary
        alias :visit_Arel_Nodes_When               :binary

        def visit_Arel_Nodes_StringJoin(o)
          visit o.left
        end

        def visit_Arel_Attribute(o)
          visit o.relation
          visit o.name
        end
        alias :visit_Arel_Attributes_Integer :visit_Arel_Attribute
        alias :visit_Arel_Attributes_Float :visit_Arel_Attribute
        alias :visit_Arel_Attributes_String :visit_Arel_Attribute
        alias :visit_Arel_Attributes_Time :visit_Arel_Attribute
        alias :visit_Arel_Attributes_Boolean :visit_Arel_Attribute
        alias :visit_Arel_Attributes_Attribute :visit_Arel_Attribute
        alias :visit_Arel_Attributes_Decimal :visit_Arel_Attribute

        def visit_Arel_Table(o)
          visit o.name
        end

        def terminal(o)
        end
        alias :visit_ActiveSupport_Multibyte_Chars :terminal
        alias :visit_ActiveSupport_StringInquirer  :terminal
        alias :visit_Arel_Nodes_Lock               :terminal
        alias :visit_Arel_Nodes_Node               :terminal
        alias :visit_Arel_Nodes_SqlLiteral         :terminal
        alias :visit_Arel_Nodes_BindParam          :terminal
        alias :visit_Arel_Nodes_Window             :terminal
        alias :visit_Arel_Nodes_True               :terminal
        alias :visit_Arel_Nodes_False              :terminal
        alias :visit_BigDecimal                    :terminal
        alias :visit_Class                         :terminal
        alias :visit_Date                          :terminal
        alias :visit_DateTime                      :terminal
        alias :visit_FalseClass                    :terminal
        alias :visit_Float                         :terminal
        alias :visit_Integer                       :terminal
        alias :visit_NilClass                      :terminal
        alias :visit_String                        :terminal
        alias :visit_Symbol                        :terminal
        alias :visit_Time                          :terminal
        alias :visit_TrueClass                     :terminal

        def visit_Arel_Nodes_InsertStatement(o)
          visit o.relation
          visit o.columns
          visit o.values
        end

        def visit_Arel_Nodes_SelectCore(o)
          visit o.projections
          visit o.source
          visit o.wheres
          visit o.groups
          visit o.windows
          visit o.havings
        end

        def visit_Arel_Nodes_SelectStatement(o)
          visit o.cores
          visit o.orders
          visit o.limit
          visit o.lock
          visit o.offset
        end

        def visit_Arel_Nodes_UpdateStatement(o)
          visit o.relation
          visit o.values
          visit o.wheres
          visit o.orders
          visit o.limit
        end

        def visit_Arel_Nodes_Comment(o)
          visit o.values
        end

        def visit_Array(o)
          o.each { |i| visit i }
        end
        alias :visit_Set :visit_Array

        def visit_Hash(o)
          o.each { |k, v| visit(k); visit(v) }
        end

        DISPATCH = dispatch_cache

        def get_dispatch_cache
          DISPATCH
        end

        def visit_Arel_Nodes_Case o, *a
          visit o.conditions, *a
          visit o.default, *a
        end
        alias :visit_Arel_Nodes_When :binary
        alias :visit_Arel_Nodes_Else :unary
    end
  end
end

module ActsAsOrderedTree
  module Transaction
    # Simple DSL to generate complex UPDATE queries.
    # Requires +record+ method.
    #
    # @api private
    module DSL
      module Shortcuts
        INFIX_OPERATIONS = Hash[
            :==   => Arel::Nodes::Equality,
            :'!=' => Arel::Nodes::NotEqual,
            :>    => Arel::Nodes::GreaterThan,
            :>=   => Arel::Nodes::GreaterThanOrEqual,
            :<    => Arel::Nodes::LessThan,
            :<=   => Arel::Nodes::LessThanOrEqual,
            :=~   => Arel::Nodes::Matches,
            :'!~' => Arel::Nodes::DoesNotMatch,
            :|    => Arel::Nodes::Or
        ]

        # generate subclasses and methods
        INFIX_OPERATIONS.each do |operator, klass|
          subclass = Class.new(klass) { include Shortcuts }
          const_set(klass.name.demodulize, subclass)
          INFIX_OPERATIONS[operator] = subclass

          define_method(operator) do |arg|
            subclass.new(self, arg)
          end
        end

        And = Class.new(Arel::Nodes::And) { include Shortcuts }

        def &(arg)
          And.new [self, arg]
        end

        # Arel::Nodes::Or is n-ary since Rails 7.2 and takes one array.
        if defined?(Arel::Nodes::Nary) && Arel::Nodes::Or <= Arel::Nodes::Nary
          def |(arg)
            INFIX_OPERATIONS[:|].new [self, arg]
          end
        end
      end

      Attribute = Class.new(Arel::Attributes::Attribute) { include Shortcuts }
      SqlLiteral = Class.new(Arel::Nodes::SqlLiteral) { include Shortcuts }

      NamedFunction = Class.new(Arel::Nodes::NamedFunction) {
        include Shortcuts
        include Arel::Math
      }

      # Create Arel::Nodes::Case node
      def switch
        Arel::Nodes::Case.new
      end

      # Create assignments expression for UPDATE statement
      #
      # @example
      #   Model.where(:parent_id => nil).update_all(set :name => switch.when(x < 10).then('OK').else('TOO LARGE'))
      #
      # @param [Hash] assignments
      def set(assignments)
        assignments.map do |attr, value|
          next unless attr.present?

          name = attr.is_a?(Arel::Attributes::Attribute) ? attr.name : attr.to_s

          quoted = record.class.connection.quote_column_name(name)
          "#{quoted} = (#{value.to_sql})"
        end.join(', ')
      end

      def attribute(name)
        name && Attribute.new(table, name.to_sym)
      end

      def expression(expr)
        SqlLiteral.new(expr.to_s)
      end

      def id
        attribute(record.ordered_tree.columns.id)
      end

      def parent_id
        attribute(record.ordered_tree.columns.parent)
      end

      def position
        attribute(record.ordered_tree.columns.position)
      end

      def depth
        attribute(record.ordered_tree.columns.depth)
      end

      def table
        record.class.arel_table
      end

      def method_missing(id, *args)
        if args.length > 0
          # function
          NamedFunction.new(id.to_s.upcase, args)
        else
          super
        end
      end
    end # module DSL
  end # module Transaction
end # module ActsAsOrderedTree