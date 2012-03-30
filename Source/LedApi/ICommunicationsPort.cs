using System.Collections.Generic;

namespace LedApi
{
    public interface ICommunicationsPort
    {
        void Send(IEnumerable<byte> data);
    }
}