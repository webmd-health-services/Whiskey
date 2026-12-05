using System;

namespace Whiskey
{
    [Obsolete("See https://github.com/webmd-health-services/Whiskey/wiki/Writing-Tasks for new pattern.")]
    public sealed class TaskAttribute : Attribute
    {
        public TaskAttribute(string name)
        {
            Name = name;
            Platform = Platform.All;
            Aliases = new string[0];
        }

        public string[] Aliases { get; set; }

        public string CommandName { get; set; }

        public string DefaultParameterName { get; set; }

        public string Name { get; private set; }

        public bool Obsolete { get; set; }

        public string ObsoleteMessage { get; set; }

        public Platform Platform { get; set; }

        public bool SupportsClean { get; set; }

        public bool SupportsInitialize { get; set; }

        public bool WarnWhenUsingAlias { get; set; }
    }
}