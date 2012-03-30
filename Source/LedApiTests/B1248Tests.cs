using System;
using System.Linq;
using LedApi;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using Rhino;
using Rhino.Mocks;

namespace LedApiTests
{
    [TestClass]
    public class B1248Tests
    {
        [TestMethod]
        public void Message_sent_should_be_of_correct_format()
        {
            var mock = MockRepository.GenerateMock<ICommunicationsPort>();
            var led = new B1248(mock);
            
            led.SetMessage("Test");

            byte[] expected = ConvertHexStringToBytes(
                    "00 02 31 06 00 35 31 42 04 54 65 73 74 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 83 02 31 06 40 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 77 02 31 06 80 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 B7 02 31 06 C0 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 F7 02 33 01");

            mock.AssertWasCalled(c => c.Send(Arg<byte[]>.List.Equal(expected)));
        }

        private byte[] ConvertHexStringToBytes(string s)
        {
            throw new NotImplementedException();
        }
    }
}
