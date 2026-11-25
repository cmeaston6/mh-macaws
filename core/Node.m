classdef Node < handle

    % Public properties
    properties
        Value
        Left
        Right
    end

    % Private properties, to prevent mutation
    properties (SetAccess = private)
        Size
        Height
        Balance
    end

    methods

        % Node constructor
        function obj = Node(value)
            obj.Value = value;
            obj.Left = Node.empty;
            obj.Right = Node.empty;
            obj.Size = 1;
            obj.Height = 0;
        end

        % Update private properties
        function Update(obj)
            obj.updateSize();
            obj.updateHeight();
            obj.updateBalance();
        end
    end

    % Helper methods
    methods (Access = private)

        % Update size on subnode change
        function updateSize(obj)
            left = 0; right = 0;
            if ~isempty(obj.Left); left = obj.Left.Size; end
            if ~isempty(obj.Right); right = obj.Right.Size; end
            obj.Size = left + right + 1;
        end
        
        % Update height on subnode change
        function updateHeight(obj)
            left = -1; right = -1;
            if ~isempty(obj.Left); left = obj.Left.Height; end
            if ~isempty(obj.Right); right = obj.Right.Height; end
            obj.Height = 1 + max(left, right);
        end

        % Update balance on subnode change
        function updateBalance(obj)
            left = -1; right = -1;
            if ~isempty(obj.Left); left = obj.Left.Height; end
            if ~isempty(obj.Right); right = obj.Right.Height; end
            obj.Balance = left-right;
        end
    end
end